# Đặc tả DTMF (Dual-Tone Multi-Frequency)

## 1. DTMF là gì?

DTMF là hệ thống tín hiệu dùng trong điện thoại analog (bấm phím) để mã hoá mỗi
phím bấm thành **tổng của hai tần số sin** (dual-tone), lấy từ một bảng 4x4:

|            | 1209 Hz | 1336 Hz | 1477 Hz | 1633 Hz |
|------------|---------|---------|---------|---------|
| **697 Hz** |    1    |    2    |    3    |    A    |
| **770 Hz** |    4    |    5    |    6    |    B    |
| **852 Hz** |    7    |    8    |    9    |    C    |
| **941 Hz** |    *    |    0    |    #    |    D    |

Mỗi ký tự = 1 tần số hàng (thấp) + 1 tần số cột (cao). Tổng cộng 8 tần số
chuẩn (theo ITU-T Q.23/Q.24), 16 ký tự có thể mã hoá.

Tín hiệu một ký tự tại thời điểm `t`:

```
x(t) = sin(2π·f_row·t) + sin(2π·f_col·t)
```

## 2. Tham số thời gian chuẩn dùng trong project

- Tần số lấy mẫu (sample rate): **8000 Hz** (đủ theo Nyquist cho tần số cao nhất 1633 Hz).
- Độ dài một tone: **200 ms** (tone_duration).
- Khoảng lặng giữa hai tone: **50 ms** (silence_duration) — để encoder/decoder phân biệt
  được 2 ký tự giống nhau liên tiếp (vd "11").

Đây là tham số mặc định, có thể chỉnh khi thử nghiệm ở `experiments/`.

## 3. Vì sao dùng thuật toán Goertzel để decode, không dùng FFT toàn dải?

FFT toàn dải tính năng lượng tại **toàn bộ N/2 tần số** trong một cửa sổ N mẫu,
trong khi DTMF chỉ cần biết năng lượng tại đúng **8 tần số đã biết trước**.
Goertzel là một dạng "tính DFT tại một tần số duy nhất" bằng bộ lọc IIR bậc 2,
độ phức tạp O(N) cho mỗi tần số thay vì O(N log N) cho toàn phổ — hiệu quả hơn
nhiều khi số tần số cần biết là cố định và nhỏ (8 << N/2).

### Công thức Goertzel

Với một cửa sổ tín hiệu `x[0..N-1]`, tần số mục tiêu `f`, sample rate `fs`:

```
k = round(N * f / fs)
ω = 2π·k / N
coeff = 2·cos(ω)

s[0] = 0, s[1] = 0
for n in 0..N-1:
    s[n+2] = x[n] + coeff·s[n+1] - s[n]

power = s[N]² + s[N+1]² - coeff·s[N]·s[N+1]
```

`power` càng lớn nghĩa là tín hiệu càng có năng lượng mạnh tại tần số `f`.

## 4. Thuật toán decode tổng quát

1. Chia tín hiệu thành các **frame ngắn** (mặc định 50 ms). Frame phải ngắn
   hơn hoặc bằng `silence_duration` để giữa hai tone liên tiếp luôn có ít
   nhất một frame "lặng" — nhờ đó decode được cả ký tự lặp ("11" → "11").
2. Với mỗi frame: tính `power` Goertzel tại 8 tần số DTMF.
3. Tìm tần số hàng có power lớn nhất trong 4 tần số hàng, tần số cột có power
   lớn nhất trong 4 tần số cột. Quy power về biên độ ước lượng
   `amp ≈ 2·√power / N` để ngưỡng không phụ thuộc kích thước frame
   (sin biên độ A cho power ≈ (A·N/2)²).
4. Nếu cả hai biên độ đều vượt ngưỡng → tra bảng ra ký tự.
   Nếu không (frame là khoảng lặng/nhiễu) → đánh dấu frame lặng.
5. Debounce: một lần bấm trải dài nhiều frame liên tiếp cùng ký tự chỉ ghi
   nhận 1 ký tự; frame lặng giữa hai lần bấm sẽ reset trạng thái, cho phép
   ghi nhận ký tự giống nhau liên tiếp.

## 5. Interface dùng chung giữa Desktop (Python) và Mobile (Dart)

Để hai bên cùng cài đặt đúng một thuật toán, thống nhất chữ ký hàm:

```
encode(digits: str, sample_rate=8000, tone_duration=0.2, silence_duration=0.05) -> samples
goertzel(samples, sample_rate, target_freq) -> power (float)
decode(samples, sample_rate=8000, frame_duration=0.05) -> digits: str
```

Xem cài đặt tham chiếu (Python) tại [`desktop/dtmf_core.py`](../desktop/dtmf_core.py)
và stub cần port sang Dart tại [`mobile/lib/dtmf/dtmf_core.dart`](../mobile/lib/dtmf/dtmf_core.dart).

## 6. Lọc nhiễu — bộ lọc dải thông (bandpass) trước khi decode

Goertzel vốn đã chọn tần rất hẹp, nhưng khi có nhiễu mạnh **nằm trong hoặc gần
dải DTMF** (giọng nói, nhạc, ù điện) năng lượng ngoài dải vẫn có thể làm sai
ước lượng biên độ. Thêm một bộ lọc dải thông trước bước chia frame giúp loại
phần năng lượng ngoài dải **697–1633 Hz**.

Dải chọn (có biên an toàn): **highpass tại 650 Hz** rồi **lowpass tại 1700 Hz**,
nối tiếp nhau. Mỗi bộ là một **biquad RBJ** ("Audio EQ Cookbook"), bậc 2, dùng
`Q = 1/√2 ≈ 0.7071` (đáp ứng Butterworth, phẳng trong dải thông).

### Hệ số biquad (tính từ tần số cắt `fc`, sample rate `fs`)

```
w0    = 2π·fc / fs
cosW0 = cos(w0),  sinW0 = sin(w0)
alpha = sinW0 / (2·Q)

a0 = 1 + alpha
a1 = -2·cosW0
a2 = 1 - alpha

# Lowpass:
b0 = (1 - cosW0)/2 ,  b1 = 1 - cosW0 ,      b2 = (1 - cosW0)/2
# Highpass:
b0 = (1 + cosW0)/2 ,  b1 = -(1 + cosW0) ,   b2 = (1 + cosW0)/2
```

Chuẩn hoá tất cả hệ số về `a0 = 1` (chia mọi hệ số cho `a0`).

### Phương trình sai phân (Direct Form I) — áp cho từng mẫu

```
y[n] = b0·x[n] + b1·x[n-1] + b2·x[n-2] - a1·y[n-1] - a2·y[n-2]
```

Áp highpass (fc = 650 Hz) lên tín hiệu gốc, rồi áp lowpass (fc = 1700 Hz) lên
kết quả. Chuỗi ra là tín hiệu đã lọc, đưa vào bước chia frame + Goertzel như cũ.

Chữ ký hàm dùng chung:

```
bandpass_filter(samples, sample_rate=8000, low_cut=650, high_cut=1700) -> samples
decode(samples, sample_rate=8000, frame_duration=0.05, filter=False) -> digits
```

`decode(..., filter=True)` = chạy `bandpass_filter` trước rồi decode. Cờ này cho
phép demo A/B "chưa lọc vs đã lọc" trên cùng một bản ghi (xem
[`../docs/DEMO.md`](../docs/DEMO.md) phần 3–4).
