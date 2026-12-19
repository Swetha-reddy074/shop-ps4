import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

/// Thrown when the ElevenLabs API key is not configured on the server.
class ElevenLabsConfigException implements Exception {
  ElevenLabsConfigException(this.message);

  final String message;

  @override
  String toString() => 'ElevenLabsConfigException: $message';
}

/// Thrown when an ElevenLabs Scribe STT request fails or returns invalid data.
class ElevenLabsApiException implements Exception {
  ElevenLabsApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() {
    final code = statusCode != null ? ' (HTTP $statusCode)' : '';
    return 'ElevenLabsApiException$code: $message';
  }
}

/// Structured transcript returned by [ElevenLabsSttService.transcribe].
class ElevenLabsTranscriptResult {
  const ElevenLabsTranscriptResult({
    required this.transcript,
    this.detectedLanguage,
  });

  final String transcript;
  final String? detectedLanguage;
}

/// Server-side client for ElevenLabs Scribe Speech-to-Text (`scribe_v1`).
///
/// Reads `session.passwords['elevenlabsApiKey']` exclusively on the server and
/// never logs or exposes the secret in error messages.
class ElevenLabsSttService {
  const ElevenLabsSttService._();

  static const String endpointUrl =
      'https://api.elevenlabs.io/v1/speech-to-text';
  static const String defaultModelId = 'scribe_v1';
  static const Duration requestTimeout = Duration(seconds: 30);

  static const Map<String, String> _contentTypes = {
    '.wav': 'audio/wav',
    '.m4a': 'audio/mp4',
    '.ogg': 'audio/ogg',
    '.mp3': 'audio/mpeg',
    '.aac': 'audio/aac',
    '.flac': 'audio/flac',
    '.webm': 'audio/webm',
  };

  /// Maps BCP-47 tags from the Flutter selector to ElevenLabs ISO-639-3 codes.
  /// Returns `null` for `indic-auto` so Scribe auto-detects Hinglish/Indic speech.
  static String? _mapLanguageCode(String? rawCode) {
    final code = (rawCode ?? '').trim().toLowerCase();
    if (code.isEmpty || code == 'indic-auto' || code == 'auto') return null;
    if (code.startsWith('hi')) return 'hin';
    if (code.startsWith('en')) return 'eng';
    if (code.startsWith('ta')) return 'tam';
    if (code.startsWith('te')) return 'tel';
    if (code.startsWith('kn')) return 'kan';
    if (code.startsWith('mr')) return 'mar';
    if (code.startsWith('bn')) return 'ben';
    if (code.startsWith('gu')) return 'guj';
    if (code.startsWith('ml')) return 'mal';
    if (code.startsWith('pa')) return 'pan';
    return null;
  }

  /// Whether a non-empty `elevenlabsApiKey` password is configured on [session].
  static bool isConfigured(Session session) {
    final key = session.passwords['elevenlabsApiKey']?.trim() ?? '';
    return key.isNotEmpty;
  }

  /// Transcribes raw audio bytes using ElevenLabs Scribe STT.
  static Future<ElevenLabsTranscriptResult> transcribe(
    Session session, {
    required Uint8List audioBytes,
    required String fileExtension,
    String? languageCode,
  }) async {
    final apiKey = session.passwords['elevenlabsApiKey']?.trim() ?? '';
    if (apiKey.isEmpty) {
      throw ElevenLabsConfigException(
        'ElevenLabs API key is not configured on this server.',
      );
    }

    final ext = fileExtension.trim().toLowerCase();
    final normalizedExt = ext.startsWith('.') ? ext : '.$ext';
    final contentType = _contentTypes[normalizedExt] ?? 'audio/wav';
    final filename = 'voice_note$normalizedExt';

    final boundary =
        '----ShopSaathiEL${DateTime.now().microsecondsSinceEpoch}${Random.secure().nextInt(999999)}';
    final bodyBytes = _buildMultipartBody(
      boundary: boundary,
      filename: filename,
      contentType: contentType,
      audioBytes: audioBytes,
      modelId: defaultModelId,
      languageCode: _mapLanguageCode(languageCode),
    );

    final httpClient = HttpClient()..connectionTimeout = requestTimeout;
    try {
      final request = await httpClient
          .postUrl(Uri.parse(endpointUrl))
          .timeout(requestTimeout);
      request.headers.set('xi-api-key', apiKey);
      request.headers.set('Accept', 'application/json');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary',
      );
      request.contentLength = bodyBytes.length;
      request.add(bodyBytes);

      final response = await request.close().timeout(requestTimeout);
      final responseText = await response
          .transform(utf8.decoder)
          .join()
          .timeout(requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final safeBody = _redactSecret(responseText, apiKey);
        final truncated = safeBody.length > 260
            ? '${safeBody.substring(0, 260)}...'
            : safeBody;
        throw ElevenLabsApiException(
          'Transcription failed: $truncated',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(responseText);
      if (decoded is! Map<String, dynamic>) {
        throw ElevenLabsApiException(
          'Unexpected response payload from ElevenLabs STT.',
          statusCode: response.statusCode,
        );
      }

      final transcript = (decoded['text'] as String?)?.trim() ?? '';
      if (transcript.isEmpty) {
        throw ElevenLabsApiException(
          'ElevenLabs returned an empty transcript. Please speak clearly and try again.',
          statusCode: response.statusCode,
        );
      }

      return ElevenLabsTranscriptResult(
        transcript: transcript,
        detectedLanguage: decoded['language_code'] as String?,
      );
    } on ElevenLabsApiException {
      rethrow;
    } on ElevenLabsConfigException {
      rethrow;
    } catch (e) {
      throw ElevenLabsApiException(
        'Voice transcription request failed: ${_redactSecret(e.toString(), apiKey)}',
      );
    } finally {
      httpClient.close(force: true);
    }
  }

  static Uint8List _buildMultipartBody({
    required String boundary,
    required String filename,
    required String contentType,
    required Uint8List audioBytes,
    required String modelId,
    required String? languageCode,
  }) {
    final builder = BytesBuilder(copy: false);

    void addField(String name, String value) {
      builder.add(
        utf8.encode(
          '--$boundary\r\n'
          'Content-Disposition: form-data; name="$name"\r\n\r\n'
          '$value\r\n',
        ),
      );
    }

    addField('model_id', modelId);
    if (languageCode != null && languageCode.isNotEmpty) {
      addField('language_code', languageCode);
    }

    builder.add(
      utf8.encode(
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="file"; filename="$filename"\r\n'
        'Content-Type: $contentType\r\n\r\n',
      ),
    );
    builder.add(audioBytes);
    builder.add(utf8.encode('\r\n--$boundary--\r\n'));

    return builder.takeBytes();
  }

  static String _redactSecret(String text, String secret) {
    if (secret.isEmpty) return text;
    return text
        .replaceAll(secret, '[REDACTED]')
        .replaceAll(Uri.encodeQueryComponent(secret), '[REDACTED]');
  }
}
