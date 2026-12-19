import 'dart:convert';

import 'package:shopsaathi_client/shopsaathi_client.dart';

/// Product candidate surfaced when an extracted item is ambiguous or unmatched.
class DraftProductCandidate {
  final int id;
  final String name;
  final String unit;
  final double price;
  final double stockQty;

  const DraftProductCandidate({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.stockQty,
  });

  factory DraftProductCandidate.fromJson(Map<String, dynamic> json) {
    return DraftProductCandidate(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? 'pcs',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stockQty: (json['stockQty'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Editable line item backing a pending Draft Action Card.
class EditableDraftItem {
  final String rawName;
  int? matchedProductId;
  String? matchedProductName;
  double quantity;
  String unit;
  double unitPrice;
  double matchScore;
  String matchStatus; // matched | ambiguous | unmatched
  String? warning;
  double? stockQty;
  final List<DraftProductCandidate> candidates;

  EditableDraftItem({
    required this.rawName,
    this.matchedProductId,
    this.matchedProductName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.matchScore,
    required this.matchStatus,
    this.warning,
    this.stockQty,
    this.candidates = const [],
  });

  double get lineTotal => quantity * unitPrice;

  void applyProduct(Product product) {
    matchedProductId = product.id;
    matchedProductName = product.name;
    unitPrice = product.price;
    unit = product.unit;
    stockQty = product.stockQty;
    matchScore = 1.0;
    matchStatus = 'matched';
    warning = null;
  }

  void applyCandidate(DraftProductCandidate candidate) {
    matchedProductId = candidate.id;
    matchedProductName = candidate.name;
    unitPrice = candidate.price;
    unit = candidate.unit;
    stockQty = candidate.stockQty;
    matchScore = 1.0;
    matchStatus = 'matched';
    warning = null;
  }
}

/// Parsed representation of [DraftAction.parsedJson] and [DraftAction.warningsJson].
class ParsedDraftData {
  final String intentType;
  final int? customerId;
  final String? customerName;
  final String paymentMode;
  final double? paymentAmount;
  final String? note;
  final DateTime? dueDate;
  final List<EditableDraftItem> items;
  final List<String> warnings;

  const ParsedDraftData({
    required this.intentType,
    this.customerId,
    this.customerName,
    required this.paymentMode,
    this.paymentAmount,
    this.note,
    this.dueDate,
    required this.items,
    required this.warnings,
  });

  static ParsedDraftData fromDraft(DraftAction draft) {
    Map<String, dynamic> parsed = const {};
    try {
      final decoded = jsonDecode(draft.parsedJson);
      if (decoded is Map<String, dynamic>) {
        parsed = decoded;
      }
    } catch (_) {
      parsed = const {};
    }

    final warnings = <String>[];
    try {
      final decodedWarnings = jsonDecode(draft.warningsJson);
      if (decodedWarnings is List) {
        for (final entry in decodedWarnings) {
          final text = entry?.toString().trim() ?? '';
          if (text.isNotEmpty) warnings.add(text);
        }
      }
    } catch (_) {
      // Ignore malformed warnings JSON gracefully.
    }

    final candidatesMap = <int, List<DraftProductCandidate>>{};
    final rawCandidates = parsed['candidatesByIndex'];
    if (rawCandidates is Map) {
      rawCandidates.forEach((key, value) {
        final idx = int.tryParse(key.toString());
        if (idx != null && value is List) {
          candidatesMap[idx] = value
              .whereType<Map>()
              .map(
                (m) => DraftProductCandidate.fromJson(
                  m.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .where((c) => c.id > 0)
              .toList();
        }
      });
    }

    final items = <EditableDraftItem>[];
    final rawItems = parsed['items'];
    if (rawItems is List) {
      for (var i = 0; i < rawItems.length; i++) {
        final raw = rawItems[i];
        if (raw is! Map) continue;
        final map = raw.map((k, v) => MapEntry(k.toString(), v));
        items.add(
          EditableDraftItem(
            rawName: (map['rawName'] as String?) ?? '',
            matchedProductId: (map['matchedProductId'] as num?)?.toInt(),
            matchedProductName: map['matchedProductName'] as String?,
            quantity: (map['quantity'] as num?)?.toDouble() ?? 1,
            unit: (map['unit'] as String?) ?? 'pcs',
            unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
            matchScore: (map['matchScore'] as num?)?.toDouble() ?? 0,
            matchStatus: (map['matchStatus'] as String?) ?? 'unmatched',
            warning: map['warning'] as String?,
            stockQty: (map['stockQty'] as num?)?.toDouble(),
            candidates: candidatesMap[i] ?? const [],
          ),
        );
      }
    }

    DateTime? dueDate;
    final rawDue = parsed['dueDate'];
    if (rawDue is String && rawDue.isNotEmpty) {
      dueDate = DateTime.tryParse(rawDue);
    }

    final rawPaymentMode = (parsed['paymentMode'] as String?)?.toLowerCase();
    final paymentMode = switch (rawPaymentMode) {
      'credit' || 'udhaar' => 'credit',
      'upi' => 'upi',
      _ => 'cash',
    };

    return ParsedDraftData(
      intentType: (parsed['intentType'] as String?) ?? draft.intentType,
      customerId: (parsed['customerId'] as num?)?.toInt(),
      customerName: parsed['customerName'] as String?,
      paymentMode: paymentMode,
      paymentAmount: (parsed['paymentAmount'] as num?)?.toDouble(),
      note: parsed['note'] as String?,
      dueDate: dueDate,
      items: items,
      warnings: warnings,
    );
  }
}

/// Helper to safely parse JSON maps for ActivityLog before/after diff pills.
Map<String, dynamic> tryParseJsonMap(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
  } catch (_) {
    // Ignore malformed JSON.
  }
  return const {};
}
