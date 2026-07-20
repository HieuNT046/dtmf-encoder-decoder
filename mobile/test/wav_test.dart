// Test WAV codec: roundtrip samples <-> WAV, va decode qua WAV van ra dung
// chuoi. Dam bao interop voi ban desktop (Python scipy.io.wavfile).

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:dtmf_mobile/dtmf/dtmf_core.dart';
import 'package:dtmf_mobile/dtmf/wav.dart';

void main() {
  group('WAV codec', () {
    test('header hop le (RIFF/WAVE/fmt/data, 8000Hz mono 16-bit)', () {
      final wav = samplesToWav([0.0, 0.5, -0.5]);
      final bd = ByteData.sublistView(wav);
      expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
      expect(String.fromCharCodes(wav.sublist(8, 12)), equals('WAVE'));
      expect(bd.getUint16(20, Endian.little), equals(1)); // PCM
      expect(bd.getUint16(22, Endian.little), equals(1)); // mono
      expect(bd.getUint32(24, Endian.little), equals(8000)); // sample rate
      expect(bd.getUint16(34, Endian.little), equals(16)); // bits/sample
      expect(wav.length, equals(44 + 3 * 2)); // header + 3 mau * 2 byte
    });

    test('roundtrip samples -> WAV -> samples (sai so < luong tu int16)', () {
      final input = [0.0, 0.25, -0.75, 1.0, -1.0, 0.123];
      final back = wavToSamples(samplesToWav(input));
      expect(back.length, equals(input.length));
      for (int i = 0; i < input.length; i++) {
        expect((back[i] - input[i]).abs() < 1e-4, isTrue,
            reason: 'mau $i lech qua nhieu: ${back[i]} vs ${input[i]}');
      }
    });

    test('encode -> WAV -> decode van ra dung chuoi', () {
      const digits = '1234A*#';
      final wav = samplesToWav(encode(digits));
      expect(decode(wavToSamples(wav)), equals(digits));
    });

    test('bytes khong phai WAV -> nem FormatException', () {
      expect(() => wavToSamples(Uint8List.fromList([1, 2, 3, 4])),
          throwsA(isA<FormatException>()));
    });
  });
}
