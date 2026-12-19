import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

/// Raw line item extracted before live PostgreSQL catalog verification.
class RawExtractedItem {
  const RawExtractedItem({
    required this.rawName,
    required this.quantity,
    required this.unit,
  });

  final String rawName;
  final double quantity;
  final String unit;

  Map<String, dynamic> toJson() => {
    'rawName': rawName,
    'quantity': quantity,
    'unit': unit,
  };
}

/// Structured output returned by [OrderExtractorService].
class ExtractionResult {
  const ExtractionResult({
    required this.intentType,
    this.customerName,
    required this.paymentMode,
    this.paymentAmount,
    this.dueDate,
    this.note,
    required this.items,
    required this.parserUsed,
  });

  /// One of: `create_order`, `restock`, `payment_received`, `unknown`.
  final String intentType;
  final String? customerName;

  /// One of: `cash`, `upi`, `credit`.
  final String paymentMode;
  final double? paymentAmount;
  final DateTime? dueDate;
  final String? note;
  final List<RawExtractedItem> items;

  /// One of: `llm`, `deterministic_fallback`.
  final String parserUsed;
}

/// Extracts structured shop actions from messy Hinglish/English messages.
///
/// Attempts a server-side structured JSON LLM call first when an API key is
/// configured in `session.passwords` (`geminiApiKey`, `openaiApiKey`, or
/// `groqApiKey`), and ALWAYS falls back cleanly to [parseDeterministic].
class OrderExtractorService {
  const OrderExtractorService._();

  static const Set<String> _validIntents = {
    'create_order',
    'restock',
    'payment_received',
    'unknown',
  };

  static const Set<String> _validPaymentModes = {'cash', 'upi', 'credit'};

  static const Map<String, String> _devanagariDigits = {
    '०': '0',
    '१': '1',
    '२': '2',
    '३': '3',
    '४': '4',
    '५': '5',
    '६': '6',
    '७': '7',
    '८': '8',
    '९': '9',
  };

  static const Map<String, String> _unitCanonicalMap = {
    'kg': 'kg',
    'kgs': 'kg',
    'kilo': 'kg',
    'kilos': 'kg',
    'kilogram': 'kg',
    'kilograms': 'kg',
    'g': 'g',
    'gm': 'g',
    'gms': 'g',
    'gram': 'g',
    'grams': 'g',
    'l': 'l',
    'ltr': 'l',
    'ltrs': 'l',
    'litre': 'l',
    'litres': 'l',
    'liter': 'l',
    'liters': 'l',
    'ml': 'ml',
    'pack': 'pack',
    'packs': 'pack',
    'pkt': 'pack',
    'pkts': 'pack',
    'packet': 'pack',
    'packets': 'pack',
    'pouch': 'pouch',
    'pouches': 'pouch',
    'bori': 'bori',
    'bag': 'bag',
    'bags': 'bag',
    'box': 'box',
    'boxes': 'box',
    'dozen': 'dozen',
    'darjan': 'dozen',
    'pc': 'pc',
    'pcs': 'pc',
    'piece': 'pc',
    'pieces': 'pc',
    'bottle': 'bottle',
    'bottles': 'bottle',
  };

  static final RegExp _unitPattern = RegExp(
    r'\b(' + _unitCanonicalMap.keys.join('|') + r')\b',
    caseSensitive: false,
  );

  /// Extracts a structured [ExtractionResult] from [rawText].
  ///
  /// Never throws on LLM failures or malformed text.
  static Future<ExtractionResult> extract(
    Session session, {
    required String rawText,
    List<String> productHints = const [],
    List<String> customerHints = const [],
    Duration llmTimeout = const Duration(seconds: 12),
  }) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return const ExtractionResult(
        intentType: 'unknown',
        paymentMode: 'cash',
        items: [],
        parserUsed: 'deterministic_fallback',
      );
    }

    final geminiKey = session.passwords['geminiApiKey']?.trim();
    final openaiKey = session.passwords['openaiApiKey']?.trim();
    final groqKey = session.passwords['groqApiKey']?.trim();

    if (geminiKey != null && geminiKey.isNotEmpty) {
      final result = await _tryGemini(
        session,
        apiKey: geminiKey,
        rawText: trimmed,
        productHints: productHints,
        customerHints: customerHints,
        timeout: llmTimeout,
      );
      if (result != null) return result;
    } else if (openaiKey != null && openaiKey.isNotEmpty) {
      final result = await _tryOpenAiCompatible(
        session,
        providerName: 'OpenAI',
        endpoint:
            'https://api.openai.com/v1/chat/completions',
        model: 'gpt-4o-mini',
        apiKey: openaiKey,
        rawText: trimmed,
        productHints: productHints,
        customerHints: customerHints,
        timeout: llmTimeout,
      );
      if (result != null) return result;
    } else if (groqKey != null && groqKey.isNotEmpty) {
      final result = await _tryOpenAiCompatible(
        session,
        providerName: 'Groq',
        endpoint: 'https://api.groq.com/openai/v1/chat/completions',
        model: 'llama-3.3-70b-versatile',
        apiKey: groqKey,
        rawText: trimmed,
        productHints: productHints,
        customerHints: customerHints,
        timeout: llmTimeout,
      );
      if (result != null) return result;
    }

    return parseDeterministic(trimmed);
  }

  /// Rock-solid zero-dependency Hinglish + English deterministic parser.
  static ExtractionResult parseDeterministic(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return const ExtractionResult(
        intentType: 'unknown',
        paymentMode: 'cash',
        items: [],
        parserUsed: 'deterministic_fallback',
      );
    }

    final normalized = _normalizeDevanagariDigits(trimmed)
        .replaceAll('½', '0.5')
        .replaceAll(RegExp(r'\b1/2\b'), '0.5')
        .replaceAll(RegExp(r'\b1/4\b'), '0.25')
        .replaceAll(RegExp(r'\b3/4\b'), '0.75')
        .replaceAll('₹', ' rs ')
        .trim();
    final lower = normalized.toLowerCase();

    final paymentMode = _detectPaymentMode(lower);
    final dueDate = _detectDueDate(lower);
    final customerExtraction = _extractCustomer(normalized);
    final customerName = customerExtraction.customerName;
    final bodyText = customerExtraction.remainingText;
    final bodyLower = bodyText.toLowerCase();

    final hasRestockCue = _hasRestockIntent(lower);
    final hasPaymentCue = _hasPaymentIntent(lower);
    final paymentAmount = _extractPaymentAmount(lower);

    // Check payment_received before item parsing when clear payment cue exists
    // and no explicit restock/order-item pattern overrides it.
    if (hasPaymentCue && !hasRestockCue && paymentAmount != null) {
      return ExtractionResult(
        intentType: 'payment_received',
        customerName: customerName,
        paymentMode: paymentMode,
        paymentAmount: paymentAmount,
        dueDate: dueDate,
        note: trimmed,
        items: const [],
        parserUsed: 'deterministic_fallback',
      );
    }

    final items = _extractItems(bodyText);

    if (items.isEmpty) {
      // Bare payment statement like "500 rs jama" or "Ramesh paid 300".
      if (hasPaymentCue) {
        return ExtractionResult(
          intentType: 'payment_received',
          customerName: customerName,
          paymentMode: paymentMode,
          paymentAmount: paymentAmount,
          dueDate: dueDate,
          note: trimmed,
          items: const [],
          parserUsed: 'deterministic_fallback',
        );
      }

      return ExtractionResult(
        intentType: 'unknown',
        customerName: customerName,
        paymentMode: paymentMode,
        paymentAmount: null,
        dueDate: dueDate,
        note: trimmed,
        items: const [],
        parserUsed: 'deterministic_fallback',
      );
    }

    final intentType = hasRestockCue ? 'restock' : 'create_order';
    return ExtractionResult(
      intentType: intentType,
      customerName: intentType == 'restock' ? null : customerName,
      paymentMode: intentType == 'restock' ? 'cash' : paymentMode,
      paymentAmount: null,
      dueDate: dueDate,
      note: _isShortNoteWorthy(bodyLower) ? trimmed : null,
      items: items,
      parserUsed: 'deterministic_fallback',
    );
  }

  static bool _isShortNoteWorthy(String lower) {
    return lower.contains('jaldi') ||
        lower.contains('urgent') ||
        lower.contains('shaam') ||
        lower.contains('subah') ||
        lower.contains('deliver') ||
        lower.contains('packing');
  }

  static String _normalizeDevanagariDigits(String input) {
    final buf = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      buf.write(_devanagariDigits[ch] ?? ch);
    }
    return buf.toString();
  }

  static String _detectPaymentMode(String lower) {
    final creditPattern = RegExp(
      r'(?:^|[\s(])(udhaar|udhar|udhaari|baaki|baki|khata|credit|baad\s+mein|baad\s+me|kal\s+dega|kal\s+dunga|kal\s+degi)(?:$|[\s),.;:])'
      r'|कल देगा|उधार|उधारी|बाकी|खाता',
      caseSensitive: false,
    );
    if (creditPattern.hasMatch(lower)) {
      return 'credit';
    }

    final upiPattern = RegExp(
      r'(?:^|\s)(upi|gpay|g-pay|google\s*pay|phonepe|phone\s*pe|paytm|online|bhim)(?:$|\s|[,.;:])',
      caseSensitive: false,
    );
    if (upiPattern.hasMatch(lower)) {
      return 'upi';
    }

    return 'cash';
  }

  static DateTime? _detectDueDate(String lower) {
    final now = DateTime.now().toUtc();
    if (lower.contains('parso') || lower.contains('परसों')) {
      return DateTime.utc(now.year, now.month, now.day).add(
        const Duration(days: 2),
      );
    }
    if (RegExp(r'\b(kal|tomorrow)\b').hasMatch(lower) || lower.contains('कल')) {
      return DateTime.utc(now.year, now.month, now.day).add(
        const Duration(days: 1),
      );
    }
    if (lower.contains('next week') || lower.contains('agle hafte')) {
      return DateTime.utc(now.year, now.month, now.day).add(
        const Duration(days: 7),
      );
    }
    return null;
  }

  static bool _hasRestockIntent(String lower) {
    return RegExp(
      r'(?:^|\s)(stock\s+aaya|maal\s+aaya|mal\s+aaya|restock|refill|added|delivery\s+aayi|stock\s+add|maal\s+add|aaya|aayi|aa\s+gaya|aa\s+gayi)(?:$|\s|[,.;:])'
      r'|स्टॉक आया|माल आया|रीस्टॉक',
      caseSensitive: false,
    ).hasMatch(lower);
  }

  static bool _hasPaymentIntent(String lower) {
    final strongPayment = RegExp(
      r'(?:^|\s)(jama|paid|received|vasool|payment|settled|clear)(?:$|\s|[,.;:])'
      r'|क्लियर|जमा|पेमेंट|वसूल|मिले|चुकता',
      caseSensitive: false,
    );
    if (strongPayment.hasMatch(lower)) {
      return true;
    }

    final phrasePayment = RegExp(
      r'\b(de\s+diya|de\s+diye|se\s+diya|se\s+diye|kar\s+diya|kar\s+diye|'
      r'bhej\s+diya|bhej\s+diye|bheje|bheja|mil\s+gaye|mil\s+gaya|mile)\b',
      caseSensitive: false,
    );
    if (phrasePayment.hasMatch(lower)) {
      return true;
    }

    return RegExp(
      r'\b(rs|rupaye|rupee|rupees|inr)\b',
      caseSensitive: false,
    ).hasMatch(lower);
  }

  static double? _extractPaymentAmount(String lower) {
    // Prefer currency-anchored numbers first (e.g., "rs 500", "500 rupaye").
    final currencyFirst = RegExp(
      r'\b(?:rs\.?|inr)\s*([\d,]+(?:\.\d+)?)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (currencyFirst != null) {
      return _parseNumberToken(currencyFirst.group(1)!);
    }

    final currencyAfter = RegExp(
      r'([\d,]+(?:\.\d+)?)\s*(?:rs\.?|rupaye|rupee|rupees|inr|/-)\b',
      caseSensitive: false,
    ).firstMatch(lower);
    if (currencyAfter != null) {
      return _parseNumberToken(currencyAfter.group(1)!);
    }

    // Bare number fallback (e.g., "Ramesh paid 750").
    final bare = RegExp(r'(-?[\d,]+(?:\.\d+)?)').firstMatch(lower);
    if (bare != null) {
      final value = _parseNumberToken(bare.group(1)!);
      if (value != null && value > 0) return value;
    }

    // Spelled number fallback.
    final spelled = _extractFirstSpelledNumber(lower);
    return spelled;
  }

  static ({String? customerName, String remainingText}) _extractCustomer(
    String input,
  ) {
    // Pattern 1: Leading label like "Mrs. Gupta: 2 kg atta" or "Ramesh: 1 oil".
    final colonMatch = RegExp(
      r'^([A-Za-z][A-Za-z.\s]{1,35}):\s*(.+)$',
      dotAll: true,
    ).firstMatch(input);
    if (colonMatch != null) {
      final candidate = _cleanCustomerName(colonMatch.group(1)!);
      if (candidate != null && !_isReservedPrefix(candidate)) {
        return (
          customerName: candidate,
          remainingText: colonMatch.group(2)!.trim(),
        );
      }
    }

    // Pattern 2: "<Name> [bhai|ji|didi|sir|madam] (ke liye|ko|ne|ka|ki|ki taraf se)"
    final hindiMatch = RegExp(
      r'^([A-Za-z\u0900-\u097F][A-Za-z\u0900-\u097F.\s]{1,32}?)\s+'
      r'(?:(?:bhai|bhaiya|ji|didi|aunty|uncle|sir|madam)\s+)?'
      r'(?:ke\s+liye|ki\s+taraf\s+se|ko|ne)\b\s*(.*)$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(input);
    if (hindiMatch != null) {
      final candidate = _cleanCustomerName(hindiMatch.group(1)!);
      if (candidate != null && !_isReservedPrefix(candidate)) {
        return (
          customerName: candidate,
          remainingText: hindiMatch.group(2)!.trim(),
        );
      }
    }

    // Pattern 3: "... from <Name>"
    final fromMatch = RegExp(
      r'\bfrom\s+([A-Za-z][A-Za-z.\s]{1,28}?)(?:$|[,.!?;:]|\s+(?:for|pls|please|need|want|paid|udhaar|credit)\b)',
      caseSensitive: false,
    ).firstMatch(input);
    if (fromMatch != null) {
      final candidate = _cleanCustomerName(fromMatch.group(1)!);
      if (candidate != null && !_isReservedPrefix(candidate)) {
        final cleanedBody = input.replaceRange(
          fromMatch.start,
          fromMatch.end,
          ' ',
        );
        return (
          customerName: candidate,
          remainingText: cleanedBody.trim(),
        );
      }
    }

    // Pattern 4: "for <Name>" (only when followed by colon/comma/end).
    final forMatch = RegExp(
      r'^for\s+([A-Za-z][A-Za-z.\s]{1,28}?)[,:]\s*(.+)$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(input);
    if (forMatch != null) {
      final candidate = _cleanCustomerName(forMatch.group(1)!);
      if (candidate != null && !_isReservedPrefix(candidate)) {
        return (
          customerName: candidate,
          remainingText: forMatch.group(2)!.trim(),
        );
      }
    }

    return (customerName: null, remainingText: input);
  }

  static String? _cleanCustomerName(String raw) {
    var cleaned = raw
        .replaceAll(
          RegExp(
            r'\b(bhai|bhaiya|ji|didi|please|pls|plz|order|for|from|send|msg|whatsapp|note)\b',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length < 2) return null;
    if (RegExp(r'^\d+$').hasMatch(cleaned)) return null;
    return cleaned;
  }

  static bool _isReservedPrefix(String name) {
    final lower = name.toLowerCase();
    const reserved = {
      'stock',
      'maal',
      'mal',
      'restock',
      'order',
      'payment',
      'cash',
      'upi',
      'credit',
      'udhaar',
      'udhar',
      'today',
      'aaj',
      'kal',
    };
    return reserved.contains(lower);
  }

  static List<RawExtractedItem> _extractItems(String body) {
    var cleaned = body;
    // Strip trailing/leading payment & intent phrases before splitting items.
    cleaned = cleaned.replaceAll(
      RegExp(
        r'\b(udhaar|udhar|udhaari|baaki|baki|khata|credit|cash|upi|gpay|g-pay|'
        r'google\s*pay|phonepe|phone\s*pe|paytm|online|bhim|baad\s+mein|baad\s+me|'
        r'kal\s+dega|stock\s+aaya|maal\s+aaya|mal\s+aaya|delivery\s+aayi|'
        r'stock\s+add|maal\s+add|restock|refill|added|aa\s+gaya|aa\s+gayi|'
        r'aaya|aayi|bhej\s+do|de\s+do|likh\s+do|kar\s+do|daal\s+do|dal\s+do|'
        r'pack\s+kar\s+do|send\s+kar\s+do|add\s+kar\s+do|bhej\s+dijiye|de\s+dijiye|'
        r'likh\s+dijiye|chahiye|dena|bhaiya|please|pls|plz|bhai|ji|sir|madam|'
        r'jaldi|urgent|deliver|delivery|order)\b',
        caseSensitive: false,
      ),
      ' ',
    );
    cleaned = cleaned.replaceAll(
      RegExp(r'उधार|उधारी|बाकी|खाता|स्टॉक आया|माल आया|रीस्टॉक|कल देगा|भेज दो|दे दो|लिख दो|चाहिए'),
      ' ',
    );

    final segments = cleaned.split(
      RegExp(r'(?:,|;|\+|&|\r?\n|\baur\b|\band\b|और)', caseSensitive: false),
    );

    final items = <RawExtractedItem>[];
    for (final segment in segments) {
      final parsed = _parseItemSegment(segment);
      if (parsed != null) {
        items.add(parsed);
      }
    }
    return items;
  }

  static RawExtractedItem? _parseItemSegment(String segment) {
    var text = segment.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return null;

    // Remove stray connector/filler words.
    text = text
        .replaceAll(
          RegExp(
            r'\b(mein|me|ka|ki|ke|ko|liye|se|pe|par|aur|and|the|of|some|with|hai|hain|tha|thi)\b',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'^(?:[:.,!?]+|-(?!\d))|[\-:.,!?]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty || text.length < 2) return null;

    double? quantity;
    String unit = 'unit';
    String remaining = text;

    // 1. Try leading numeric quantity (including optional negative for guardrail tests).
    final leadingNum = RegExp(
      r'^(-?\d+(?:\.\d+)?)\s*(.*)$',
    ).firstMatch(remaining);
    if (leadingNum != null) {
      quantity = double.tryParse(leadingNum.group(1)!);
      remaining = leadingNum.group(2)!.trim();
    }

    // 2. Try leading spelled Hindi/English number if no numeric match.
    if (quantity == null) {
      final spelledMatch = _matchLeadingSpelledNumber(remaining);
      if (spelledMatch != null) {
        quantity = spelledMatch.value;
        remaining = spelledMatch.rest;
      }
    }

    // 3. Try trailing numeric quantity (e.g., "atta 2 kg" or "sugar 3").
    if (quantity == null) {
      final trailingNum = RegExp(
        r'^(.*?)\s+(-?\d+(?:\.\d+)?)\s*([a-zA-Z]+)?$',
      ).firstMatch(remaining);
      if (trailingNum != null) {
        final maybeName = trailingNum.group(1)!.trim();
        final maybeQty = double.tryParse(trailingNum.group(2)!);
        final maybeUnit = trailingNum.group(3)?.toLowerCase();
        if (maybeName.isNotEmpty && maybeQty != null) {
          quantity = maybeQty;
          remaining = maybeName;
          if (maybeUnit != null && _unitCanonicalMap.containsKey(maybeUnit)) {
            unit = _unitCanonicalMap[maybeUnit]!;
          }
        }
      }
    }

    // 4. Extract attached or leading/trailing unit from remaining text.
    if (unit == 'unit') {
      // Handle compact form like "5kg" already split or attached to number earlier.
      final compactLeading = RegExp(
        r'^(-?\d+(?:\.\d+)?)([a-zA-Z]+)\s+(.+)$',
      ).firstMatch(text);
      if (compactLeading != null) {
        final compactUnit = compactLeading.group(2)!.toLowerCase();
        if (_unitCanonicalMap.containsKey(compactUnit)) {
          quantity = double.tryParse(compactLeading.group(1)!);
          unit = _unitCanonicalMap[compactUnit]!;
          remaining = compactLeading.group(3)!.trim();
        }
      }
    }

    if (unit == 'unit') {
      final unitMatch = _unitPattern.firstMatch(remaining);
      if (unitMatch != null) {
        final rawUnit = unitMatch.group(1)!.toLowerCase();
        final canonical = _unitCanonicalMap[rawUnit];
        if (canonical != null) {
          // Only strip unit if it's NOT part of a pure product size like "5kg" attached after name
          // or if there is still a meaningful product name left.
          final withoutUnit = remaining
              .replaceRange(unitMatch.start, unitMatch.end, ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
          if (withoutUnit.length >= 2) {
            unit = canonical;
            remaining = withoutUnit;
          }
        }
      }
    }

    remaining = remaining
        .replaceAll(RegExp(r'^(?:[:.,!?]+|-(?!\d))|[\-:.,!?]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Reject gibberish / pure numbers / tiny junk tokens.
    if (remaining.length < 2 || RegExp(r'^[\d\W]+$').hasMatch(remaining)) {
      return null;
    }

    // Avoid turning filler-only phrases into fake items.
    final meaningfulWords = remaining
        .split(' ')
        .where((w) => w.length >= 2)
        .toList();
    if (meaningfulWords.isEmpty) return null;

    // Require either an explicit quantity OR a multi-letter product token.
    // Pure conversational chatter with no quantity and generic stopwords is skipped.
    final lowerName = remaining.toLowerCase();
    const chatterWords = {
      'hello',
      'hi',
      'hey',
      'namaste',
      'ok',
      'okay',
      'thanks',
      'thank',
      'you',
      'good',
      'morning',
      'evening',
      'night',
      'test',
      'testing',
      'asdf',
      'qwerty',
      'blah',
      'haha',
      'hmm',
    };
    if (quantity == null &&
        meaningfulWords.every((w) => chatterWords.contains(w.toLowerCase()))) {
      return null;
    }
    if (lowerName == 'rs' || lowerName == 'rupaye' || lowerName == 'rupees') {
      return null;
    }

    return RawExtractedItem(
      rawName: remaining,
      quantity: quantity ?? 1.0,
      unit: unit,
    );
  }

  static ({double value, String rest})? _matchLeadingSpelledNumber(String text) {
    const entries = <(String, double)>[
      ('aadha', 0.5),
      ('adha', 0.5),
      ('आधा', 0.5),
      ('half', 0.5),
      ('sawa', 1.25),
      ('savva', 1.25),
      ('dedh', 1.5),
      ('डेढ़', 1.5),
      ('डेढ', 1.5),
      ('dhai', 2.5),
      ('ढाई', 2.5),
      ('ढाय', 2.5),
      ('barah', 12.0),
      ('बारह', 12.0),
      ('twelve', 12.0),
      ('twenty', 20.0),
      ('bees', 20.0),
      ('बीस', 20.0),
      ('paanch', 5.0),
      ('panch', 5.0),
      ('पांच', 5.0),
      ('पाँच', 5.0),
      ('five', 5.0),
      ('chaar', 4.0),
      ('char', 4.0),
      ('चार', 4.0),
      ('four', 4.0),
      ('teen', 3.0),
      ('तीन', 3.0),
      ('three', 3.0),
      ('chhah', 6.0),
      ('chhe', 6.0),
      ('che', 6.0),
      ('छह', 6.0),
      ('six', 6.0),
      ('saat', 7.0),
      ('sat', 7.0),
      ('सात', 7.0),
      ('seven', 7.0),
      ('aath', 8.0),
      ('aat', 8.0),
      ('आठ', 8.0),
      ('eight', 8.0),
      ('nau', 9.0),
      ('नौ', 9.0),
      ('nine', 9.0),
      ('das', 10.0),
      ('दस', 10.0),
      ('ten', 10.0),
      ('two', 2.0),
      ('do', 2.0),
      ('दो', 2.0),
      ('one', 1.0),
      ('ek', 1.0),
      ('एक', 1.0),
    ];

    final parts = text.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;
    final first = parts.first.toLowerCase();
    for (final (word, value) in entries) {
      if (first == word) {
        return (value: value, rest: parts.sublist(1).join(' ').trim());
      }
    }
    return null;
  }

  static double? _extractFirstSpelledNumber(String lower) {
    const map = <String, double>{
      'ek': 1,
      'एक': 1,
      'one': 1,
      'do': 2,
      'दो': 2,
      'two': 2,
      'teen': 3,
      'तीन': 3,
      'three': 3,
      'char': 4,
      'chaar': 4,
      'चार': 4,
      'four': 4,
      'paanch': 5,
      'panch': 5,
      'पांच': 5,
      'five': 5,
      'das': 10,
      'दस': 10,
      'ten': 10,
      'sau': 100,
      'सौ': 100,
      'hazaar': 1000,
      'hajar': 1000,
    };
    for (final token in lower.split(RegExp(r'[\s,.;:]+'))) {
      if (map.containsKey(token)) return map[token];
    }
    return null;
  }

  static double? _parseNumberToken(String raw) {
    return double.tryParse(raw.replaceAll(',', ''));
  }

  static String _buildSystemPrompt({
    required List<String> productHints,
    required List<String> customerHints,
  }) {
    final prodText = productHints.take(40).join(', ');
    final custText = customerHints.take(25).join(', ');
    return 'You extract structured retail shop operations from messy Hinglish '
        'or English voice transcripts and WhatsApp messages. '
        'Respond ONLY with a valid JSON object matching this schema:\n'
        '{"intentType":"create_order|restock|payment_received|unknown",'
        '"customerName":string|null,'
        '"paymentMode":"cash|upi|credit",'
        '"paymentAmount":number|null,'
        '"dueDate":string|null,'
        '"note":string|null,'
        '"items":[{"rawName":string,"quantity":number,"unit":string}]}\n'
        'Known products: [$prodText]\n'
        'Known customers: [$custText]';
  }

  static Future<ExtractionResult?> _tryGemini(
    Session session, {
    required String apiKey,
    required String rawText,
    required List<String> productHints,
    required List<String> customerHints,
    required Duration timeout,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-3.5-flash-lite:generateContent?key=${Uri.encodeQueryComponent(apiKey)}',
    );
    final payload = {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text':
                  '${_buildSystemPrompt(productHints: productHints, customerHints: customerHints)}\n\n'
                  'Message: "$rawText"',
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.0,
        'responseMimeType': 'application/json',
      },
    };

    final body = await _postJson(
      session,
      providerName: 'Gemini',
      uri: uri,
      headers: const {'Content-Type': 'application/json'},
      payload: payload,
      secretToRedact: apiKey,
      timeout: timeout,
    );
    if (body == null) return null;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final candidates = decoded['candidates'];
        if (candidates is List && candidates.isNotEmpty) {
          final content = (candidates.first as Map)['content'];
          final parts = (content is Map) ? content['parts'] : null;
          if (parts is List && parts.isNotEmpty) {
            final text = (parts.first as Map)['text'];
            if (text is String) {
              return _tryParseLlmJson(text);
            }
          }
        }
      }
    } catch (e) {
      session.log('Gemini JSON parse fallback: $e', level: LogLevel.warning);
    }
    return null;
  }

  static Future<ExtractionResult?> _tryOpenAiCompatible(
    Session session, {
    required String providerName,
    required String endpoint,
    required String model,
    required String apiKey,
    required String rawText,
    required List<String> productHints,
    required List<String> customerHints,
    required Duration timeout,
  }) async {
    final payload = {
      'model': model,
      'temperature': 0.0,
      'response_format': {'type': 'json_object'},
      'messages': [
        {
          'role': 'system',
          'content': _buildSystemPrompt(
            productHints: productHints,
            customerHints: customerHints,
          ),
        },
        {'role': 'user', 'content': rawText},
      ],
    };

    final body = await _postJson(
      session,
      providerName: providerName,
      uri: Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      payload: payload,
      secretToRedact: apiKey,
      timeout: timeout,
    );
    if (body == null) return null;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final choices = decoded['choices'];
        if (choices is List && choices.isNotEmpty) {
          final message = (choices.first as Map)['message'];
          final content = (message is Map) ? message['content'] : null;
          if (content is String) {
            return _tryParseLlmJson(content);
          }
        }
      }
    } catch (e) {
      session.log(
        '$providerName JSON parse fallback: $e',
        level: LogLevel.warning,
      );
    }
    return null;
  }

  static Future<String?> _postJson(
    Session session, {
    required String providerName,
    required Uri uri,
    required Map<String, String> headers,
    required Map<String, dynamic> payload,
    required String secretToRedact,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      headers.forEach(request.headers.set);
      final encoded = utf8.encode(jsonEncode(payload));
      request.contentLength = encoded.length;
      request.add(encoded);

      final response = await request.close().timeout(timeout);
      final responseText = await utf8.decodeStream(response).timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final safe = _redactSecret(responseText, secretToRedact)
            .replaceAll(RegExp(r'\s+'), ' ');
        final truncated = safe.length > 180 ? '${safe.substring(0, 180)}...' : safe;
        session.log(
          '$providerName extractor HTTP ${response.statusCode}: $truncated',
          level: LogLevel.warning,
        );
        return null;
      }
      return responseText;
    } catch (e) {
      final safe = _redactSecret(e.toString(), secretToRedact);
      session.log(
        '$providerName extractor unavailable, falling back: $safe',
        level: LogLevel.warning,
      );
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static String _redactSecret(String text, String secret) {
    if (secret.isEmpty) return text;
    var redacted = text.replaceAll(secret, '[REDACTED]');
    final urlEncoded = Uri.encodeQueryComponent(secret);
    if (urlEncoded.isNotEmpty && urlEncoded != secret) {
      redacted = redacted.replaceAll(urlEncoded, '[REDACTED]');
    }
    return redacted;
  }

  static ExtractionResult? _tryParseLlmJson(String rawJsonText) {
    final trimmed = rawJsonText
        .trim()
        .replaceAll(RegExp(r'^```(?:json)?\s*'), '')
        .replaceAll(RegExp(r'\s*```$'), '')
        .trim();
    final decoded = jsonDecode(trimmed);
    if (decoded is! Map<String, dynamic>) return null;

    final rawIntent = (decoded['intentType'] as String?)?.trim() ?? 'unknown';
    if (!_validIntents.contains(rawIntent)) return null;

    final rawPaymentMode =
        (decoded['paymentMode'] as String?)?.trim().toLowerCase() ?? 'cash';
    final paymentMode = _validPaymentModes.contains(rawPaymentMode)
        ? rawPaymentMode
        : 'cash';

    final customerName = (decoded['customerName'] as String?)?.trim();
    final note = (decoded['note'] as String?)?.trim();

    double? paymentAmount;
    final rawAmt = decoded['paymentAmount'];
    if (rawAmt is num) {
      paymentAmount = rawAmt.toDouble();
    } else if (rawAmt is String) {
      paymentAmount = double.tryParse(rawAmt.replaceAll(',', ''));
    }

    DateTime? dueDate;
    final rawDue = decoded['dueDate'];
    if (rawDue is String && rawDue.trim().isNotEmpty) {
      dueDate = DateTime.tryParse(rawDue.trim())?.toUtc();
    }

    final items = <RawExtractedItem>[];
    final rawItems = decoded['items'];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is! Map) continue;
        final name = (entry['rawName'] as String?)?.trim() ?? '';
        if (name.isEmpty) continue;
        final qtyVal = entry['quantity'];
        final double qty = qtyVal is num
            ? qtyVal.toDouble()
            : (double.tryParse('$qtyVal') ?? 1.0);
        final rawUnit = (entry['unit'] as String?)?.trim().toLowerCase() ?? 'unit';
        final unit = _unitCanonicalMap[rawUnit] ?? (rawUnit.isEmpty ? 'unit' : rawUnit);
        items.add(RawExtractedItem(rawName: name, quantity: qty, unit: unit));
      }
    }

    return ExtractionResult(
      intentType: rawIntent,
      customerName: (customerName == null || customerName.isEmpty)
          ? null
          : customerName,
      paymentMode: paymentMode,
      paymentAmount: paymentAmount,
      dueDate: dueDate,
      note: (note == null || note.isEmpty) ? null : note,
      items: items,
      parserUsed: 'llm',
    );
  }
}
