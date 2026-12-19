import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Captures microphone audio as 16kHz mono PCM16 and wraps it in a clean WAV
/// container in pure Dart so uploads work identically on Web, Android, iOS,
/// and Desktop without temp files or blob fetches.
class AudioRecorderService {
  static const int sampleRate = 16000;
  static const int numChannels = 1;
  static const int bitsPerSample = 16;

  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _streamSub;
  final BytesBuilder _pcmBuffer = BytesBuilder(copy: false);
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  /// Checks microphone permission without triggering the OS prompt.
  Future<bool> hasPermissionWithoutPrompt() async {
    try {
      return await _recorder.hasPermission(request: false);
    } catch (_) {
      return false;
    }
  }

  /// Requests microphone permission from the OS.
  Future<bool> requestPermission() async {
    try {
      return await _recorder.hasPermission(request: true);
    } catch (_) {
      return false;
    }
  }

  /// Starts streaming PCM16 audio into memory.
  Future<void> start() async {
    if (_isRecording) return;
    _pcmBuffer.clear();

    final supported = await _recorder.isEncoderSupported(
      AudioEncoder.pcm16bits,
    );
    if (!supported) {
      throw UnsupportedError(
        'Microphone recording is not supported on this device or browser. Please paste your message instead.',
      );
    }

    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: numChannels,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
    );

    _isRecording = true;
    _streamSub = stream.listen(
      (chunk) {
        _pcmBuffer.add(chunk);
      },
      onError: (_) {
        // Error surfaced on stop if buffer is empty.
      },
    );
  }

  /// Amplitude stream for subtle live level feedback while recording.
  Stream<Amplitude> amplitudeStream() {
    return _recorder.onAmplitudeChanged(const Duration(milliseconds: 120));
  }

  /// Stops recording and returns WAV-encoded bytes wrapped in [ByteData].
  Future<ByteData> stopAndBuildWav() async {
    _isRecording = false;
    await _recorder.stop();
    await _streamSub?.cancel();
    _streamSub = null;

    final pcmBytes = _pcmBuffer.takeBytes();
    if (pcmBytes.isEmpty) {
      throw StateError(
        'No audio was captured. Please hold closer to the microphone and try again.',
      );
    }

    return _wrapPcm16AsWav(pcmBytes);
  }

  Future<void> cancel() async {
    _isRecording = false;
    await _streamSub?.cancel();
    _streamSub = null;
    _pcmBuffer.clear();
    try {
      await _recorder.cancel();
    } catch (_) {
      // Safe cleanup.
    }
  }

  Future<void> dispose() async {
    await cancel();
    try {
      await _recorder.dispose();
    } catch (_) {
      // Safe cleanup.
    }
  }

  ByteData _wrapPcm16AsWav(Uint8List pcmBytes) {
    final dataSize = pcmBytes.length;
    final byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
    final blockAlign = numChannels * (bitsPerSample ~/ 8);

    final wav = ByteData(44 + dataSize);
    // RIFF chunk descriptor
    _writeAscii(wav, 0, 'RIFF');
    wav.setUint32(4, 36 + dataSize, Endian.little);
    _writeAscii(wav, 8, 'WAVE');
    // fmt sub-chunk
    _writeAscii(wav, 12, 'fmt ');
    wav.setUint32(16, 16, Endian.little); // PCM sub-chunk size
    wav.setUint16(20, 1, Endian.little); // PCM audio format
    wav.setUint16(22, numChannels, Endian.little);
    wav.setUint32(24, sampleRate, Endian.little);
    wav.setUint32(28, byteRate, Endian.little);
    wav.setUint16(32, blockAlign, Endian.little);
    wav.setUint16(34, bitsPerSample, Endian.little);
    // data sub-chunk
    _writeAscii(wav, 36, 'data');
    wav.setUint32(40, dataSize, Endian.little);

    final outputBytes = wav.buffer.asUint8List();
    outputBytes.setRange(44, 44 + dataSize, pcmBytes);
    return wav;
  }

  void _writeAscii(ByteData data, int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      data.setUint8(offset + i, value.codeUnitAt(i));
    }
  }
}
