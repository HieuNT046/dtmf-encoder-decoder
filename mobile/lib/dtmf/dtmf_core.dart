/// DTMF encode/decode core (Goertzel algorithm) - Dart port.
///
/// Phai giu dung interface va tham so nhu ban tham chieu Python tai
/// desktop/dtmf_core.py, de dam bao hai ben tuong thich (vd file WAV encode
/// tren desktop phai decode dung tren mobile va nguoc lai). Xem cong thuc
/// Goertzel va thuat toan decode day du tai ../../../core/SPEC.md.
library dtmf_core;

import 'dart:math';

const int sampleRate = 8000;
const double toneDuration = 0.2; // seconds
const double silenceDuration = 0.05; // seconds
const double frameDuration = 0.05; // seconds, dung cho decode()

const List<int> rowFreqs = [697, 770, 852, 941];
const List<int> colFreqs = [1209, 1336, 1477, 1633];

const List<List<String>> keypad = [
  ['1', '2', '3', 'A'],
  ['4', '5', '6', 'B'],
  ['7', '8', '9', 'C'],
  ['*', '0', '#', 'D'],
];

/// Nguong bien do (0..1, tin hieu da chuan hoa ve max=1; moi thanh phan tone
/// co bien do ~0.5). Xem desktop/dtmf_core.py::AMPLITUDE_THRESHOLD.
const double amplitudeThreshold = 0.15;

/// Map ky tu -> (tan so hang, tan so cot), dung tu keypad/rowFreqs/colFreqs.
/// Tuong duong CHAR_TO_FREQS ben Python.
final Map<String, List<int>> charToFreqs = {
  for (int r = 0; r < 4; r++)
    for (int c = 0; c < 4; c++) keypad[r][c]: [rowFreqs[r], colFreqs[c]],
};

/// Sinh tin hieu DTMF (List<double>, gia tri trong [-1, 1]) cho chuoi [digits].
/// Cung cong thuc desktop/dtmf_core.py::encode():
/// sin(2*pi*fRow*t) + sin(2*pi*fCol*t), roi chuan hoa ve max=1.
List<double> encode(
  String digits, {
  int rate = sampleRate,
  double tone = toneDuration,
  double silence = silenceDuration,
}) {
  final int toneSamples = (rate * tone).toInt();
  final int silenceSamples = (rate * silence).toInt();

  final List<double> signal = [];
  for (final rawCh in digits.split('')) {
    final ch = rawCh.toUpperCase();
    final freqs = charToFreqs[ch];
    if (freqs == null) {
      throw ArgumentError('Ky tu khong hop le trong bang DTMF: $ch');
    }
    final int fRow = freqs[0];
    final int fCol = freqs[1];
    for (int n = 0; n < toneSamples; n++) {
      final double t = n / rate;
      signal.add(sin(2 * pi * fRow * t) + sin(2 * pi * fCol * t));
    }
    for (int n = 0; n < silenceSamples; n++) {
      signal.add(0.0);
    }
  }

  if (signal.isEmpty) return signal;

  // Chuan hoa ve max bien do = 1 (giong signal /= np.max(np.abs(signal))).
  double peak = 0.0;
  for (final s in signal) {
    final double a = s.abs();
    if (a > peak) peak = a;
  }
  if (peak > 0) {
    for (int i = 0; i < signal.length; i++) {
      signal[i] /= peak;
    }
  }
  return signal;
}

/// Tinh nang luong (power) tai [targetFreq] cho mot cua so [samples].
/// Cai dat theo bo loc IIR bac 2 (Goertzel), xem SPEC.md muc 3.
double goertzel(List<double> samples, int rate, double targetFreq) {
  final int n = samples.length;
  if (n == 0) return 0.0;

  final int k = (n * targetFreq / rate).round();
  final double omega = 2 * pi * k / n;
  final double coeff = 2 * cos(omega);

  double sPrev = 0.0;
  double sPrev2 = 0.0;
  for (final sample in samples) {
    final double s = sample + coeff * sPrev - sPrev2;
    sPrev2 = sPrev;
    sPrev = s;
  }

  return sPrev2 * sPrev2 + sPrev * sPrev - coeff * sPrev * sPrev2;
}

/// Bien tan dai thong (bandpass) bao tron 8 tan so DTMF (697..1633 Hz) + bien
/// an toan. Xem core/SPEC.md muc 6.
const double bandpassLowCut = 650.0; // Hz, cat tan so thap hon (highpass)
const double bandpassHighCut = 1700.0; // Hz, cat tan so cao hon (lowpass)

/// Loc dai thong [samples] bang 2 bo loc biquad RBJ noi tiep (highpass @
/// [bandpassLowCut] roi lowpass @ [bandpassHighCut], Q = 1/sqrt(2) kieu
/// Butterworth). Muc dich: loai nang luong nhieu nam ngoai dai DTMF truoc khi
/// decode. Cong thuc he so + phuong trinh sai phan tai core/SPEC.md muc 6 —
/// phai giong het ben Python de hai ben tuong thich.
List<double> bandpassFilter(
  List<double> samples, {
  int rate = sampleRate,
  double lowCut = bandpassLowCut,
  double highCut = bandpassHighCut,
}) {
  const double q = 0.70710678118; // 1/sqrt(2), dap ung Butterworth phang
  final highpassed = _biquad(samples, rate, lowCut, q, highpass: true);
  return _biquad(highpassed, rate, highCut, q, highpass: false);
}

/// Mot bo loc biquad RBJ (Direct Form I). [highpass] = true -> highpass,
/// false -> lowpass. Cong thuc he so theo "Audio EQ Cookbook" (RBJ).
List<double> _biquad(
  List<double> x,
  int rate,
  double freq,
  double qFactor, {
  required bool highpass,
}) {
  final double w0 = 2 * pi * freq / rate;
  final double cosW0 = cos(w0);
  final double sinW0 = sin(w0);
  final double alpha = sinW0 / (2 * qFactor);

  final double a0 = 1 + alpha;
  final double a1 = -2 * cosW0;
  final double a2 = 1 - alpha;

  final double b0, b1, b2;
  if (highpass) {
    b0 = (1 + cosW0) / 2;
    b1 = -(1 + cosW0);
    b2 = (1 + cosW0) / 2;
  } else {
    b0 = (1 - cosW0) / 2;
    b1 = 1 - cosW0;
    b2 = (1 - cosW0) / 2;
  }

  // Chuan hoa he so ve a0 = 1.
  final double nb0 = b0 / a0, nb1 = b1 / a0, nb2 = b2 / a0;
  final double na1 = a1 / a0, na2 = a2 / a0;

  final int n = x.length;
  final List<double> y = List<double>.filled(n, 0.0);
  double x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0;
  for (int i = 0; i < n; i++) {
    final double xi = x[i];
    final double yi = nb0 * xi + nb1 * x1 + nb2 * x2 - na1 * y1 - na2 * y2;
    y[i] = yi;
    x2 = x1;
    x1 = xi;
    y2 = y1;
    y1 = yi;
  }
  return y;
}

/// Giai ma [samples] thanh chuoi ky tu DTMF. Chia tin hieu thanh cac frame
/// ngan (mac dinh 50ms), moi frame xac dinh 1 ky tu (hoac khoang lang);
/// mot lan bam = mot chuoi frame lien tiep cung ky tu, ngan cach boi frame
/// lang. Giong logic desktop/dtmf_core.py::decode().
String decode(
  List<double> samples, {
  int rate = sampleRate,
  double frame = frameDuration,
  bool filter = false,
}) {
  if (filter) {
    samples = bandpassFilter(samples, rate: rate);
  }

  final int frameSize = (rate * frame).toInt();
  if (frameSize <= 0 || samples.isEmpty) return '';

  final StringBuffer result = StringBuffer();
  String? lastChar;

  for (int start = 0; start + frameSize <= samples.length; start += frameSize) {
    final frameSamples = samples.sublist(start, start + frameSize);

    final rowPowers = [for (final f in rowFreqs) goertzel(frameSamples, rate, f.toDouble())];
    final colPowers = [for (final f in colFreqs) goertzel(frameSamples, rate, f.toDouble())];

    final int rowIdx = _argMax(rowPowers);
    final int colIdx = _argMax(colPowers);

    // Quy power ve bien do uoc luong (amp ~ 2*sqrt(power)/N) de nguong khong
    // phu thuoc kich thuoc frame (sin bien do A cho power ~ (A*N/2)^2).
    final double rowAmp = 2 * sqrt(rowPowers[rowIdx]) / frameSize;
    final double colAmp = 2 * sqrt(colPowers[colIdx]) / frameSize;

    String? ch;
    if (rowAmp > amplitudeThreshold && colAmp > amplitudeThreshold) {
      ch = keypad[rowIdx][colIdx];
    } else {
      ch = null; // khoang lang / nhieu
    }

    // debounce: mot lan bam trai dai nhieu frame lien tiep chi ghi nhan 1 ky
    // tu; frame lang giua hai lan bam se reset last_char.
    if (ch != lastChar) {
      if (ch != null) result.write(ch);
      lastChar = ch;
    }
  }

  return result.toString();
}

/// Chi so cua phan tu lon nhat trong [values] (giong np.argmax).
int _argMax(List<double> values) {
  int idx = 0;
  double best = values[0];
  for (int i = 1; i < values.length; i++) {
    if (values[i] > best) {
      best = values[i];
      idx = i;
    }
  }
  return idx;
}
