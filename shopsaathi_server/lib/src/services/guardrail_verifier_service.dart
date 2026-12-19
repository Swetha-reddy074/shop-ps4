import 'dart:convert';
import 'dart:math';

import '../generated/protocol.dart';
import 'order_extractor_service.dart';

/// Verified result produced by [GuardrailVerifierService.verify].
class VerificationResult {
  const VerificationResult({
    required this.parsedItems,
    this.matchedCustomerId,
    this.matchedCustomerName,
    required this.warnings,
    required this.confidence,
    required this.candidatesByIndex,
    required this.parsedJson,
    required this.warningsJson,
  });

  final List<ParsedDraftItem> parsedItems;
  final int? matchedCustomerId;
  final String? matchedCustomerName;
  final List<String> warnings;
  final double confidence;
  final Map<String, List<Map<String, dynamic>>> candidatesByIndex;
  final String parsedJson;
  final String warningsJson;
}

/// Precision and business-safety guardrail layer between AI extraction and
/// human confirmation.
class GuardrailVerifierService {
  const GuardrailVerifierService._();

  static const double matchedThreshold = 0.78;
  static const double ambiguousThreshold = 0.50;
  static const double customerMatchThreshold = 0.65;
  static const double maxReasonableQuantity = 500.0;

  /// Matches extracted items & customer against live shop [products] and
  /// [customers], applying stock, quantity sanity, and credit-limit checks.
  static VerificationResult verify({
    required ExtractionResult extraction,
    required List<Product> products,
    required List<Customer> customers,
  }) {
    final warnings = <String>[];
    final parsedItems = <ParsedDraftItem>[];
    final candidatesByIndex = <String, List<Map<String, dynamic>>>{};

    double scoreAccumulator = 0.0;
    double penalty = 0.0;
    double estimatedOrderTotal = 0.0;

    // 1. Fuzzy-match customer name against live Customers.
    Customer? matchedCustomer;
    if (extraction.customerName != null &&
        extraction.customerName!.trim().isNotEmpty) {
      final customerMatch = _findBestCustomer(
        extraction.customerName!,
        customers,
      );
      if (customerMatch != null &&
          customerMatch.score >= customerMatchThreshold) {
        matchedCustomer = customerMatch.customer;
      } else {
        warnings.add(
          'Customer "${extraction.customerName}" not found in Khata. '
          'You can select or create them before confirming.',
        );
        penalty += 0.08;
      }
    }

    // 2. Match each extracted line item against live Products (name + aliases).
    for (var i = 0; i < extraction.items.length; i++) {
      final raw = extraction.items[i];
      final ranked = _rankProducts(raw.rawName, products);
      final topCandidates = ranked.take(3).toList();

      candidatesByIndex['$i'] = topCandidates
          .map(
            (c) => <String, dynamic>{
              'id': c.product.id,
              'name': c.product.name,
              'unit': c.product.unit,
              'price': c.product.price,
              'stockQty': c.product.stockQty,
            },
          )
          .toList();

      final best = ranked.isNotEmpty ? ranked.first : null;
      final bestScore = best?.score ?? 0.0;
      final roundedScore = _round2(bestScore);

      String matchStatus;
      if (best != null && bestScore >= matchedThreshold) {
        matchStatus = 'matched';
      } else if (best != null && bestScore >= ambiguousThreshold) {
        matchStatus = 'ambiguous';
      } else {
        matchStatus = 'unmatched';
      }

      scoreAccumulator += matchStatus == 'unmatched'
          ? max(0.0, bestScore * 0.5)
          : bestScore;

      final itemWarnings = <String>[];

      // Quantity sanity guardrails.
      if (raw.quantity <= 0) {
        final msg = 'Invalid quantity (${_fmt(raw.quantity)}) for "${raw.rawName}".';
        itemWarnings.add(msg);
        warnings.add(msg);
        penalty += 0.25;
      } else if (raw.quantity > maxReasonableQuantity) {
        final msg =
            'Unusually large quantity (${_fmt(raw.quantity)}) for "${raw.rawName}". '
            'Please verify before confirming.';
        itemWarnings.add(msg);
        warnings.add(msg);
        penalty += 0.20;
      }

      int? matchedProductId;
      String? matchedProductName;
      double? unitPrice;
      double? stockQty;
      var effectiveUnit = raw.unit;

      if (matchStatus == 'matched' || matchStatus == 'ambiguous') {
        final product = best!.product;
        matchedProductId = product.id;
        matchedProductName = product.name;
        unitPrice = product.price;
        stockQty = product.stockQty;
        if (effectiveUnit == 'unit' || effectiveUnit.isEmpty) {
          effectiveUnit = product.unit;
        }

        if (matchStatus == 'ambiguous') {
          final candidateNames = topCandidates
              .map((c) => c.product.name)
              .join(', ');
          final msg =
              'Uncertain match for "${raw.rawName}". Top options: $candidateNames.';
          itemWarnings.add(msg);
          warnings.add(msg);
          penalty += 0.12;
        }

        if (raw.quantity > 0) {
          estimatedOrderTotal += raw.quantity * product.price;
        }

        // Stock shortfall & low-stock crossing guardrails for orders.
        if (extraction.intentType == 'create_order' && raw.quantity > 0) {
          if (raw.quantity > product.stockQty) {
            final msg =
                'Stock shortfall for ${product.name}: need ${_fmt(raw.quantity)}, '
                'only ${_fmt(product.stockQty)} ${product.unit} in stock.';
            itemWarnings.add(msg);
            warnings.add(msg);
            penalty += 0.15;
          } else {
            final remaining = product.stockQty - raw.quantity;
            if (remaining <= product.lowStockThreshold) {
              final msg =
                  '${product.name} will drop to ${_fmt(remaining)} ${product.unit} '
                  '(below threshold ${_fmt(product.lowStockThreshold)}).';
              itemWarnings.add(msg);
              warnings.add(msg);
            }
          }
        }
      } else {
        final msg = topCandidates.isNotEmpty
            ? 'No close match for "${raw.rawName}". Select a product manually '
                  '(closest: ${topCandidates.first.product.name}).'
            : 'No product found for "${raw.rawName}". Select a product manually.';
        itemWarnings.add(msg);
        warnings.add(msg);
        penalty += 0.25;
      }

      parsedItems.add(
        ParsedDraftItem(
          rawName: raw.rawName,
          quantity: raw.quantity,
          unit: effectiveUnit,
          matchedProductId: matchedProductId,
          matchedProductName: matchedProductName,
          unitPrice: unitPrice,
          matchScore: roundedScore,
          matchStatus: matchStatus,
          warning: itemWarnings.isEmpty ? null : itemWarnings.join(' '),
          stockQty: stockQty,
        ),
      );
    }

    // 3. Credit limit guardrail.
    if (extraction.intentType == 'create_order' &&
        extraction.paymentMode == 'credit' &&
        matchedCustomer != null) {
      final projectedBalance =
          matchedCustomer.balanceDue + estimatedOrderTotal;
      if (projectedBalance > matchedCustomer.creditLimit) {
        warnings.add(
          '${matchedCustomer.name} credit limit warning: '
          '₹${_fmt(matchedCustomer.balanceDue)} + ₹${_fmt(estimatedOrderTotal)} = '
          '₹${_fmt(projectedBalance)} > ₹${_fmt(matchedCustomer.creditLimit)} limit.',
        );
        penalty += 0.10;
      }
    }

    // 4. Intent-specific guardrails & overall confidence.
    double rawConfidence;
    if (extraction.intentType == 'unknown') {
      warnings.add(
        'Could not confidently parse this message. Please review or edit manually.',
      );
      rawConfidence = 0.15;
    } else if (extraction.intentType == 'payment_received') {
      rawConfidence = 0.94;
      if (extraction.paymentAmount == null || extraction.paymentAmount! <= 0) {
        warnings.add('Payment amount is missing or invalid.');
        penalty += 0.30;
      }
      if (matchedCustomer == null) {
        warnings.add('Select a customer to record this payment.');
        penalty += 0.25;
      } else if (extraction.paymentAmount != null &&
          extraction.paymentAmount! > matchedCustomer.balanceDue &&
          matchedCustomer.balanceDue >= 0) {
        warnings.add(
          'Payment ₹${_fmt(extraction.paymentAmount!)} exceeds current due '
          '₹${_fmt(matchedCustomer.balanceDue)} for ${matchedCustomer.name}.',
        );
      }
    } else {
      rawConfidence = parsedItems.isEmpty
          ? 0.20
          : scoreAccumulator / parsedItems.length;
    }

    final confidence = _round2((rawConfidence - penalty).clamp(0.05, 0.99));

    final parsedMap = <String, dynamic>{
      'intentType': extraction.intentType,
      'customerId': matchedCustomer?.id,
      'customerName': matchedCustomer?.name ?? extraction.customerName,
      'paymentMode': extraction.paymentMode,
      'paymentAmount': extraction.paymentAmount,
      'note': extraction.note,
      'dueDate': extraction.dueDate?.toUtc().toIso8601String(),
      'items': parsedItems.map((item) => item.toJson()).toList(),
      'candidatesByIndex': candidatesByIndex,
    };

    return VerificationResult(
      parsedItems: parsedItems,
      matchedCustomerId: matchedCustomer?.id,
      matchedCustomerName: matchedCustomer?.name ?? extraction.customerName,
      warnings: warnings,
      confidence: confidence,
      candidatesByIndex: candidatesByIndex,
      parsedJson: jsonEncode(parsedMap),
      warningsJson: jsonEncode(warnings),
    );
  }

  static List<({Product product, double score})> _rankProducts(
    String rawName,
    List<Product> products,
  ) {
    final scored = <({Product product, double score})>[];
    final normalizedQuery = _normalize(rawName);
    if (normalizedQuery.isEmpty) return scored;

    for (final product in products) {
      var best = _similarity(normalizedQuery, _normalize(product.name));
      for (final alias in product.aliasesCsv.split(',')) {
        final normAlias = _normalize(alias);
        if (normAlias.isEmpty) continue;
        final aliasScore = _similarity(normalizedQuery, normAlias);
        if (aliasScore > best) {
          best = aliasScore;
        }
      }
      scored.add((product: product, score: best));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored;
  }

  static ({Customer customer, double score})? _findBestCustomer(
    String rawCustomerName,
    List<Customer> customers,
  ) {
    final normQuery = _normalize(rawCustomerName);
    if (normQuery.isEmpty || customers.isEmpty) return null;

    ({Customer customer, double score})? best;
    for (final customer in customers) {
      final normFull = _normalize(customer.name);
      var score = _similarity(normQuery, normFull);

      // Boost matching against first/last name tokens (e.g. "Ramesh" -> "Ramesh Verma").
      final nameTokens = normFull.split(' ').where((t) => t.length >= 2);
      for (final token in nameTokens) {
        if (token == normQuery) {
          score = max(score, 0.90);
        } else {
          final tokenSim = _levenshteinSimilarity(normQuery, token);
          if (tokenSim >= 0.80) {
            score = max(score, tokenSim * 0.92);
          }
        }
      }

      if (best == null || score > best.score) {
        best = (customer: customer, score: score);
      }
    }
    return best;
  }

  static double _similarity(String query, String target) {
    if (query.isEmpty || target.isEmpty) return 0.0;
    if (query == target) return 1.0;

    final queryTokens = query
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toSet();
    final targetTokens = target
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toSet();

    // Token overlap / containment score.
    final intersection = queryTokens.intersection(targetTokens).length;
    double tokenScore = 0.0;
    if (queryTokens.isNotEmpty && targetTokens.isNotEmpty) {
      final recall = intersection / queryTokens.length;
      final precision = intersection / targetTokens.length;
      final jaccard =
          intersection / queryTokens.union(targetTokens).length;
      tokenScore = (recall * 0.55) + (precision * 0.25) + (jaccard * 0.20);
      if (recall == 1.0 && queryTokens.isNotEmpty) {
        tokenScore = max(tokenScore, 0.88);
      }
    }

    // Substring containment bonus.
    double substringBonus = 0.0;
    if (query.length >= 3 &&
        (target.contains(query) || query.contains(target))) {
      substringBonus = 0.15;
    }

    final levSim = _levenshteinSimilarity(query, target);
    final combined = max(levSim, tokenScore + substringBonus);
    return combined.clamp(0.0, 0.99);
  }

  static double _levenshteinSimilarity(String a, String b) {
    if (a == b) return 1.0;
    final maxLen = max(a.length, b.length);
    if (maxLen == 0) return 1.0;
    final dist = _levenshteinDistance(a, b);
    return (1.0 - (dist / maxLen)).clamp(0.0, 1.0);
  }

  static int _levenshteinDistance(String a, String b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (j) => j);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      final ca = a.codeUnitAt(i - 1);
      for (var j = 1; j <= b.length; j++) {
        final cost = ca == b.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = min(
          min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[b.length];
  }

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u0900-\u097F\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static double _round2(double value) => (value * 100).round() / 100.0;

  static String _fmt(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }
}
