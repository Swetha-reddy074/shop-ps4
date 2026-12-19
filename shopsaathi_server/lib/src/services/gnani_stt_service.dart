import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Thrown when the Gnani Vachana API key is not configured on the server.
class GnaniConfigException implements Exception {
  GnaniConfigException(this.message);

  final String message;

  @override
  String toString() => 'GnaniConfigException: $message';
}

/// Thrown when a Gnani Vachana STT request fails or returns an invalid payload.
class GnaniApiException implements Exception {
  GnaniApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() {
    final code = statusCode != null ? ' (HTTP $statusCode)' : '';
    return 'GnaniApiException$code: $message';
  }
}

/// Structured result returned by [GnaniSttService.transcribe].
class GnaniTranscriptResult {
  const GnaniTranscriptResult({
    required this.transcript,
    required this.languageCode,
    this.detectedLanguage,
  });

  final String transcript;
  final String languageCode;
  final String? detectedLanguage;
}

/// Server-side client for Gnani Vachana REST STT v3 (`prisma-v3.0`).
///
/// Reads `session.passwords['gnaniApiKey']` exclusively on the server and
/// never logs or exposes the secret in error messages.
class GnaniSttService {
  const GnaniSttService._();

  static const String endpointUrl = 'https://api.vachana.ai/stt/v3';
  static const String defaultModel = 'prisma-v3.0';
  static const String defaultLanguageCode = 'indic-auto';
  static const String defaultFormat = 'codemix';
  static const int maxKeyterms = 50;

  static const Map<String, String> _contentTypes = {
    '.wav': 'audio/wav',
    '.m4a': 'audio/mp4',
    '.ogg': 'audio/ogg',
    '.mp3': 'audio/mpeg',
    '.aac': 'audio/aac',
    '.flac': 'audio/flac',
  };

  /// Normalizes and validates an uploaded audio file extension.
  static String normalizeExtension(String rawExtension) {
    var ext = rawExtension.trim().toLowerCase();
    if (ext.isEmpty) {
      return '.m4a';
    }
    if (!ext.startsWith('.')) {
      ext = '.$ext';
    }
    if (ext == '.mp4') {
      ext = '.m4a';
    }
    if (ext == '.wave') {
      ext = '.wav';
    }
    if (!_contentTypes.containsKey(ext)) {
      throw GnaniApiException(
        'Unsupported audio format "$rawExtension". Supported formats: '
        '${_contentTypes.keys.join(', ')}.',
      );
    }
    return ext;
  }

  /// Builds a deduplicated, domain-adapted list of shop keyterms from live
  /// [products] (names + aliases) and [customers] (names), capped at [maxTerms].
  static List<String> buildShopKeyterms({
    required List<Product> products,
    required List<Customer> customers,
    int maxTerms = maxKeyterms,
  }) {
    final seen = <String>{};
    final result = <String>[];

    void addTerm(String raw) {
      if (result.length >= maxTerms) return;
      final cleaned = raw.replaceAll(RegExp(r'[\r\n,]+'), ' ').trim();
      if (cleaned.length < 2) return;
      final key = cleaned.toLowerCase();
      if (seen.add(key)) {
        result.add(cleaned);
      }
    }

    for (final product in products) {
      addTerm(product.name);
      if (result.length >= maxTerms) break;
    }
    for (final product in products) {
      for (final alias in product.aliasesCsv.split(',')) {
        addTerm(alias);
        if (result.length >= maxTerms) break;
      }
      if (result.length >= maxTerms) break;
    }
    for (final customer in customers) {
      addTerm(customer.name);
      if (result.length >= maxTerms) break;
    }

    return result;
  }

  /// Transcribes [audioBytes] via Gnani Vachana REST STT v3.
  static Future<GnaniTranscriptResult> transcribe(
    Session session, {
    required Uint8List audioBytes,
    required String fileExtension,
    String? languageCode,
    List<String> keyterms = const [],
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final apiKey = session.passwords['gnaniApiKey']?.trim();
    if (apiKey == null || apiKey.isEmpty) {
      throw GnaniConfigException(
        'Gnani STT is not configured. Set "gnaniApiKey" in server passwords '
        'or Serverpod Cloud secrets.',
      );
    }
    if (audioBytes.isEmpty) {
      throw GnaniApiException('Audio recording is empty.');
    }

    final normalizedExt = normalizeExtension(fileExtension);
    final mimeType = _contentTypes[normalizedExt] ?? 'application/octet-stream';
    final effectiveLanguage =
        (languageCode == null || languageCode.trim().isEmpty)
        ? defaultLanguageCode
        : languageCode.trim();
    final boundedKeyterms = _dedupeAndCap(keyterms, maxKeyterms);

    final boundary = _generateBoundary();
    final bodyBytes = _buildMultipartBody(
      boundary: boundary,
      fields: {
        'model': defaultModel,
        'language_code': effectiveLanguage,
        'format': defaultFormat,
        if (boundedKeyterms.isNotEmpty) 'keyterms': boundedKeyterms.join(','),
      },
      fileFieldName: 'audio_file',
      filename: 'voice_note$normalizedExt',
      fileContentType: mimeType,
      fileBytes: audioBytes,
    );

    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client
          .postUrl(Uri.parse(endpointUrl))
          .timeout(timeout);
      request.headers.set('X-API-Key-ID', apiKey);
      request.headers.set('Accept', 'application/json');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary',
      );
      request.contentLength = bodyBytes.length;
      request.add(bodyBytes);

      final response = await request.close().timeout(timeout);
      final responseText = await utf8.decodeStream(response).timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final safeSnippet = _sanitizeErrorSnippet(responseText, apiKey);
        session.log(
          'Gnani STT failed with HTTP ${response.statusCode}: $safeSnippet',
          level: LogLevel.warning,
        );
        throw GnaniApiException(
          'Voice transcription failed (HTTP ${response.statusCode}). '
          '${safeSnippet.isNotEmpty ? safeSnippet : "Please try again."}',
          statusCode: response.statusCode,
        );
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(responseText);
      } on FormatException {
        throw GnaniApiException(
          'Gnani STT returned invalid JSON.',
          statusCode: response.statusCode,
        );
      }

      final transcript = extractTranscriptFromPayload(decoded)?.trim();
      if (transcript == null || transcript.isEmpty) {
        throw GnaniApiException(
          'No speech detected in the audio recording. Please try speaking clearly.',
          statusCode: response.statusCode,
        );
      }

      String? detectedLanguage;
      if (decoded is Map<String, dynamic>) {
        final lang = decoded['language_code'] ?? decoded['detected_language'];
        if (lang is String && lang.trim().isNotEmpty) {
          detectedLanguage = lang.trim();
        } else if (decoded['data'] is Map<String, dynamic>) {
          final nested =
              (decoded['data'] as Map<String, dynamic>)['language_code'];
          if (nested is String && nested.trim().isNotEmpty) {
            detectedLanguage = nested.trim();
          }
        }
      }

      return GnaniTranscriptResult(
        transcript: transcript,
        languageCode: effectiveLanguage,
        detectedLanguage: detectedLanguage,
      );
    } on SocketException {
      throw GnaniApiException(
        'Could not reach Gnani voice service. Check internet connectivity.',
      );
    } on HttpException catch (e) {
      throw GnaniApiException(
        'HTTP error contacting Gnani voice service: '
        '${_sanitizeErrorSnippet(e.message, apiKey)}',
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Robustly extracts the transcript string from common Gnani JSON shapes.
  static String? extractTranscriptFromPayload(dynamic decoded) {
    if (decoded is String) {
      return decoded.trim().isEmpty ? null : decoded.trim();
    }
    if (decoded is! Map) {
      return null;
    }

    for (final key in ['transcript', 'text']) {
      final value = decoded[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    final data = decoded['data'];
    if (data is Map) {
      for (final key in ['transcript', 'text']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
    }

    final results = decoded['results'];
    if (results is List && results.isNotEmpty) {
      final first = results.first;
      if (first is Map) {
        final direct = first['transcript'] ?? first['text'];
        if (direct is String && direct.trim().isNotEmpty) {
          return direct.trim();
        }
        final alternatives = first['alternatives'];
        if (alternatives is List && alternatives.isNotEmpty) {
          final alt = alternatives.first;
          if (alt is Map) {
            final altText = alt['transcript'] ?? alt['text'];
            if (altText is String && altText.trim().isNotEmpty) {
              return altText.trim();
            }
          }
        }
      }
    }

    return null;
  }

  static List<String> _dedupeAndCap(List<String> terms, int limit) {
    final seen = <String>{};
    final out = <String>[];
    for (final term in terms) {
      if (out.length >= limit) break;
      final cleaned = term.replaceAll(RegExp(r'[\r\n,]+'), ' ').trim();
      if (cleaned.length < 2) continue;
      if (seen.add(cleaned.toLowerCase())) {
        out.add(cleaned);
      }
    }
    return out;
  }

  static String _generateBoundary() {
    final rng = Random.secure();
    final suffix = List<int>.generate(
      12,
      (_) => rng.nextInt(16),
    ).map((b) => b.toRadixString(16)).join();
    return '----ShopSaathiBoundary$suffix';
  }

  static Uint8List _buildMultipartBody({
    required String boundary,
    required Map<String, String> fields,
    required String fileFieldName,
    required String filename,
    required String fileContentType,
    required Uint8List fileBytes,
  }) {
    final builder = BytesBuilder(copy: false);

    void writeAscii(String value) => builder.add(utf8.encode(value));

    for (final entry in fields.entries) {
      writeAscii('--$boundary\r\n');
      writeAscii(
        'Content-Disposition: form-data; name="${entry.key}"\r\n\r\n',
      );
      writeAscii('${entry.value}\r\n');
    }

    writeAscii('--$boundary\r\n');
    writeAscii(
      'Content-Disposition: form-data; name="$fileFieldName"; '
      'filename="$filename"\r\n',
    );
    writeAscii('Content-Type: $fileContentType\r\n\r\n');
    builder.add(fileBytes);
    writeAscii('\r\n--$boundary--\r\n');

    return builder.takeBytes();
  }

  static String _sanitizeErrorSnippet(String body, String secretKey) {
    var sanitized = body.replaceAll(secretKey, '[REDACTED]').trim();
    if (sanitized.length > 200) {
      sanitized = '${sanitized.substring(0, 200)}...';
    }
    return sanitized.replaceAll(RegExp(r'\s+'), ' ');
  }
}
