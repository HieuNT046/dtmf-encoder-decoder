"""DTMF encode/decode core (Goertzel algorithm).

Xem đặc tả đầy đủ tại ../core/SPEC.md.
Đây là cài đặt tham chiếu dùng chung cho desktop app, evaluate.py, và experiments/.
Mobile (Dart) phải port cùng thuật toán theo cùng interface tại
mobile/lib/dtmf/dtmf_core.dart.
"""

import numpy as np

SAMPLE_RATE = 8000
TONE_DURATION = 0.2
SILENCE_DURATION = 0.05

ROW_FREQS = [697, 770, 852, 941]
COL_FREQS = [1209, 1336, 1477, 1633]

KEYPAD = [
    ["1", "2", "3", "A"],
    ["4", "5", "6", "B"],
    ["7", "8", "9", "C"],
    ["*", "0", "#", "D"],
]

CHAR_TO_FREQS = {
    KEYPAD[r][c]: (ROW_FREQS[r], COL_FREQS[c])
    for r in range(4)
    for c in range(4)
}


def encode(digits, sample_rate=SAMPLE_RATE, tone_duration=TONE_DURATION,
           silence_duration=SILENCE_DURATION):
    """Sinh tín hiệu DTMF (numpy float32 array) cho chuỗi ký tự `digits`."""
    tone_samples = int(sample_rate * tone_duration)
    silence_samples = int(sample_rate * silence_duration)
    t = np.arange(tone_samples) / sample_rate

    chunks = []
    for ch in digits:
        ch = ch.upper()
        if ch not in CHAR_TO_FREQS:
            raise ValueError(f"Ky tu khong hop le trong bang DTMF: {ch!r}")
        f_row, f_col = CHAR_TO_FREQS[ch]
        tone = np.sin(2 * np.pi * f_row * t) + np.sin(2 * np.pi * f_col * t)
        chunks.append(tone)
        chunks.append(np.zeros(silence_samples))

    if not chunks:
        return np.zeros(0, dtype=np.float32)

    signal = np.concatenate(chunks).astype(np.float32)
    signal /= np.max(np.abs(signal))
    return signal


def goertzel(samples, sample_rate, target_freq):
    """Tinh nang luong (power) tai `target_freq` cho mot cua so `samples`."""
    n = len(samples)
    if n == 0:
        return 0.0
    k = round(n * target_freq / sample_rate)
    omega = 2 * np.pi * k / n
    coeff = 2 * np.cos(omega)

    s_prev, s_prev2 = 0.0, 0.0
    for sample in samples:
        s = sample + coeff * s_prev - s_prev2
        s_prev2 = s_prev
        s_prev = s

    power = s_prev2 ** 2 + s_prev ** 2 - coeff * s_prev * s_prev2
    return power


# Frame phai ngan hon silence_duration de luon co it nhat 1 frame "lang" giua
# hai tone lien tiep — nho do decode duoc ca ky tu lap ("11" -> "11").
FRAME_DURATION = 0.05

# Nguong bien do (0..1, tin hieu da chuan hoa ve max=1; moi thanh phan tone
# co bien do ~0.5). TODO(experiments/evaluate): hieu chinh thuc nghiem khi
# co nhieu manh (xem experiments/).
AMPLITUDE_THRESHOLD = 0.15


def decode(samples, sample_rate=SAMPLE_RATE, frame_duration=FRAME_DURATION):
    """Giai ma tin hieu DTMF thanh chuoi ky tu.

    Chia tin hieu thanh cac frame ngan (mac dinh 50ms), moi frame xac dinh
    ky tu (hoac khoang lang); mot lan bam = mot chuoi frame lien tiep cung
    ky tu, ngan cach nhau boi frame lang.
    """
    frame_size = int(sample_rate * frame_duration)
    if frame_size <= 0 or len(samples) == 0:
        return ""

    result = []
    last_char = None

    for start in range(0, len(samples) - frame_size + 1, frame_size):
        frame = samples[start:start + frame_size]

        row_powers = [goertzel(frame, sample_rate, f) for f in ROW_FREQS]
        col_powers = [goertzel(frame, sample_rate, f) for f in COL_FREQS]

        row_idx = int(np.argmax(row_powers))
        col_idx = int(np.argmax(col_powers))

        # power Goertzel cua sin bien do A xap xi (A*N/2)^2 -> quy ve bien do
        # de nguong khong phu thuoc kich thuoc frame
        row_amp = 2 * np.sqrt(row_powers[row_idx]) / frame_size
        col_amp = 2 * np.sqrt(col_powers[col_idx]) / frame_size

        if row_amp > AMPLITUDE_THRESHOLD and col_amp > AMPLITUDE_THRESHOLD:
            ch = KEYPAD[row_idx][col_idx]
        else:
            ch = None  # khoang lang / nhieu

        # debounce: mot lan bam trai dai nhieu frame lien tiep chi ghi nhan
        # 1 ky tu; frame lang giua hai lan bam se reset last_char
        if ch != last_char:
            if ch is not None:
                result.append(ch)
            last_char = ch

    return "".join(result)


if __name__ == "__main__":
    demo_input = "1234A*#"
    signal = encode(demo_input)
    decoded = decode(signal)

    print(f"Input : {demo_input}")
    print(f"Decoded: {decoded}")
    print("OK" if decoded == demo_input else "MISMATCH")
