/// Lop bao (wrapper) cho audio I/O: ghi am PCM16 tu micro va phat tin hieu
/// DTMF da encode. Tach rieng khoi UI de de test/thay the.
///
/// Ghi am: dung `record` o che do stream PCM16 (encoder pcm16bits) @ 8000Hz
/// mono — lay mau tho de dua vao Goertzel decode. KHONG dung file nen (m4a/aac)
/// vi DSP can mau tho.
/// Phat: dung `audioplayers` phat tu bytes WAV dung trong bo nho.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';

import '../dtmf/dtmf_core.dart' show sampleRate;
import '../dtmf/wav.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  StreamSubscription<Uint8List>? _sub;
  final BytesBuilder _pcmBuffer = BytesBuilder();
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  /// Kiem tra + xin quyen micro. Tra ve true neu duoc phep.
  Future<bool> hasPermission() => _recorder.hasPermission();

  /// Bat dau ghi am PCM16 mono @ [rate] Hz. Cac chunk byte duoc gom vao buffer,
  /// [stopRecordingToSamples] se chuyen thanh `List<double>`.
  Future<void> startRecording({int rate = sampleRate}) async {
    if (_isRecording) return;
    if (!await hasPermission()) {
      throw StateError('Chua duoc cap quyen micro.');
    }
    _pcmBuffer.clear();
    final stream = await _recorder.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: rate,
        numChannels: 1,
      ),
    );
    _isRecording = true;
    _sub = stream.listen(_pcmBuffer.add);
  }

  /// Dung ghi am va tra ve mau tin hieu ([-1, 1]) tu PCM16 da thu.
  Future<List<double>> stopRecordingToSamples() async {
    if (!_isRecording) return const [];
    await _recorder.stop();
    await _sub?.cancel();
    _sub = null;
    _isRecording = false;
    return _pcm16BytesToSamples(_pcmBuffer.toBytes());
  }

  /// Phat tin hieu [samples] ([-1, 1]) qua loa (dong goi thanh WAV trong bo nho).
  Future<void> playSamples(List<double> samples, {int rate = sampleRate}) async {
    final wav = samplesToWav(samples, rate: rate);
    await _player.play(BytesSource(wav, mimeType: 'audio/wav'));
  }

  Future<void> stopPlaying() => _player.stop();

  /// Giai phong tai nguyen.
  Future<void> dispose() async {
    await _sub?.cancel();
    await _recorder.dispose();
    await _player.dispose();
  }

  /// PCM16 little-endian bytes -> `List<double>` ([-1, 1]).
  static List<double> _pcm16BytesToSamples(Uint8List bytes) {
    final int count = bytes.length ~/ 2;
    final ByteData bd = ByteData.sublistView(bytes);
    final List<double> samples = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      samples[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return samples;
  }
}
