/// Doc/ghi file WAV PCM 16-bit mono — de trao doi tin hieu voi ban desktop
/// (Python scipy.io.wavfile). Dung sample rate mac dinh 8000 Hz nhu core.
///
/// - [samplesToWav]: `List<double>` trong [-1, 1] -> bytes WAV (header 44 byte).
/// - [wavToSamples]: bytes WAV -> `List<double>` trong [-1, 1].
///
/// Chi ho tro PCM 16-bit; day la dinh dang scipy.io.wavfile.write dung khi
/// ghi mang int16, va du cho nhu cau DTMF (xem core/SPEC.md).
library;

import 'dart:typed_data';

import 'dtmf_core.dart' show sampleRate;

/// Chuyen [samples] (gia tri [-1, 1]) thanh bytes file WAV PCM 16-bit mono.
Uint8List samplesToWav(List<double> samples, {int rate = sampleRate}) {
  const int bitsPerSample = 16;
  const int numChannels = 1;
  final int byteRate = rate * numChannels * bitsPerSample ~/ 8;
  final int blockAlign = numChannels * bitsPerSample ~/ 8;
  final int dataSize = samples.length * 2;

  final bytes = BytesBuilder();
  final ByteData header = ByteData(44);
  // RIFF chunk
  header.setUint8(0, 0x52); // 'R'
  header.setUint8(1, 0x49); // 'I'
  header.setUint8(2, 0x46); // 'F'
  header.setUint8(3, 0x46); // 'F'
  header.setUint32(4, 36 + dataSize, Endian.little);
  header.setUint8(8, 0x57); // 'W'
  header.setUint8(9, 0x41); // 'A'
  header.setUint8(10, 0x56); // 'V'
  header.setUint8(11, 0x45); // 'E'
  // fmt subchunk
  header.setUint8(12, 0x66); // 'f'
  header.setUint8(13, 0x6D); // 'm'
  header.setUint8(14, 0x74); // 't'
  header.setUint8(15, 0x20); // ' '
  header.setUint32(16, 16, Endian.little); // subchunk1Size (PCM)
  header.setUint16(20, 1, Endian.little); // audioFormat = 1 (PCM)
  header.setUint16(22, numChannels, Endian.little);
  header.setUint32(24, rate, Endian.little);
  header.setUint32(28, byteRate, Endian.little);
  header.setUint16(32, blockAlign, Endian.little);
  header.setUint16(34, bitsPerSample, Endian.little);
  // data subchunk
  header.setUint8(36, 0x64); // 'd'
  header.setUint8(37, 0x61); // 'a'
  header.setUint8(38, 0x74); // 't'
  header.setUint8(39, 0x61); // 'a'
  header.setUint32(40, dataSize, Endian.little);
  bytes.add(header.buffer.asUint8List());

  final ByteData pcm = ByteData(dataSize);
  for (int i = 0; i < samples.length; i++) {
    // clamp ve [-1, 1] roi scale sang int16.
    double s = samples[i];
    if (s > 1.0) s = 1.0;
    if (s < -1.0) s = -1.0;
    final int v = (s * 32767).round().clamp(-32768, 32767);
    pcm.setInt16(i * 2, v, Endian.little);
  }
  bytes.add(pcm.buffer.asUint8List());

  return bytes.toBytes();
}

/// Doc bytes file WAV PCM 16-bit mono thanh `List<double>` ([-1, 1]).
/// Tim chunk "data" theo header thay vi gia dinh offset co dinh, de doc duoc
/// ca file co chunk phu (vd LIST) do cong cu khac sinh ra.
List<double> wavToSamples(Uint8List wav) {
  if (wav.length < 12) {
    throw const FormatException('File WAV qua ngan / khong hop le.');
  }
  final ByteData data = ByteData.sublistView(wav);
  // Kiem tra "RIFF" ... "WAVE".
  if (_tag(wav, 0) != 'RIFF' || _tag(wav, 8) != 'WAVE') {
    throw const FormatException('Khong phai file WAV (thieu RIFF/WAVE).');
  }

  int bitsPerSample = 16;
  int offset = 12;
  while (offset + 8 <= wav.length) {
    final String chunkId = _tag(wav, offset);
    final int chunkSize = data.getUint32(offset + 4, Endian.little);
    final int body = offset + 8;

    if (chunkId == 'fmt ') {
      bitsPerSample = data.getUint16(body + 14, Endian.little);
    } else if (chunkId == 'data') {
      if (bitsPerSample != 16) {
        throw FormatException('Chi ho tro PCM 16-bit (nhan $bitsPerSample-bit).');
      }
      final int end = (body + chunkSize <= wav.length) ? body + chunkSize : wav.length;
      final int count = (end - body) ~/ 2;
      final List<double> samples = List<double>.filled(count, 0.0);
      for (int i = 0; i < count; i++) {
        samples[i] = data.getInt16(body + i * 2, Endian.little) / 32768.0;
      }
      return samples;
    }
    // Chunk co do dai le duoc padding 1 byte cho chan.
    offset = body + chunkSize + (chunkSize.isOdd ? 1 : 0);
  }
  throw const FormatException('Khong tim thay chunk "data" trong file WAV.');
}

String _tag(Uint8List b, int offset) =>
    String.fromCharCodes(b.sublist(offset, offset + 4));
