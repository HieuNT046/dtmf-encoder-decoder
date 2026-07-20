// Unit test cho DTMF core (Dart port). Kiem chung thuat toan thuan so
// (encode -> decode roundtrip) truoc khi dung toi mic/loa, de tach bach loi
// thuat toan khoi loi phan cung. Doi chieu voi ban tham chieu Python tai
// desktop/dtmf_core.py (cung input phai ra cung ket qua).
//
// Chay: cd mobile && flutter test   (hoac `dart test`)

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:dtmf_mobile/dtmf/dtmf_core.dart';

void main() {
  group('encode/decode roundtrip', () {
    test('demo string "1234A*#" giai ma lai dung', () {
      const input = '1234A*#';
      final signal = encode(input);
      expect(decode(signal), equals(input));
    });

    test('tat ca 16 ky tu DTMF', () {
      const input = '123A456B789C*0#D';
      final signal = encode(input);
      expect(decode(signal), equals(input));
    });

    test('ky tu lap lien tiep ("11", "000") van tach dung', () {
      expect(decode(encode('11')), equals('11'));
      expect(decode(encode('000')), equals('000'));
    });

    test('chuoi rong -> tin hieu rong -> chuoi rong', () {
      expect(encode('').isEmpty, isTrue);
      expect(decode(encode('')), equals(''));
    });

    test('chu thuong duoc chuan hoa thanh chu hoa (a -> A)', () {
      expect(decode(encode('a')), equals('A'));
    });
  });

  group('encode', () {
    test('do dai tin hieu = so ky tu * (tone + silence) samples', () {
      final signal = encode('5');
      final expected =
          (sampleRate * toneDuration).toInt() + (sampleRate * silenceDuration).toInt();
      expect(signal.length, equals(expected));
    });

    test('tin hieu duoc chuan hoa ve bien do <= 1', () {
      final signal = encode('500');
      for (final s in signal) {
        expect(s.abs() <= 1.0 + 1e-9, isTrue);
      }
    });

    test('ky tu khong hop le nem ArgumentError', () {
      expect(() => encode('X'), throwsArgumentError);
    });
  });

  group('bandpassFilter', () {
    test('loc khong pha tin hieu sach (decode filter=true van dung)', () {
      const input = '1234A*#';
      expect(decode(encode(input), filter: true), equals(input));
    });

    test('loc giu do dai tin hieu', () {
      final signal = encode('500');
      expect(bandpassFilter(signal).length, equals(signal.length));
    });
  });

  group('goertzel', () {
    test('power cao tai tan so co mat, thap tai tan so vang', () {
      // Tao mot tone thuan 770 Hz (tan so hang cua phim "5").
      final rate = sampleRate;
      final n = (rate * 0.05).toInt();
      final samples = [
        for (int i = 0; i < n; i++) sin(2 * pi * 770 * i / rate),
      ];
      final present = goertzel(samples, rate, 770);
      final absent = goertzel(samples, rate, 1633);
      expect(present > absent, isTrue);
    });
  });
}
