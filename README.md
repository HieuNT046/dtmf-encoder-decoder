# dtmf-encoder-decoder

DTMF (Dual-Tone Multi-Frequency) encode/decode — bài tập nhóm môn Xử lý tín
hiệu số. Triển khai trên Desktop (Python) và Mobile (Flutter), dùng chung
một thuật toán cốt lõi (Goertzel).

## Cấu trúc thư mục

```
.
├── core/           # đặc tả thuật toán DTMF + Goertzel (SPEC.md)
├── desktop/        # dtmf_core.py (đã chạy được), dtmf_app.py, evaluate.py
├── mobile/         # Flutter app (skeleton, xem mobile/README.md)
├── experiments/    # sinh dữ liệu test, đo SNR/accuracy, biểu đồ
└── docs/           # dàn ý báo cáo/slide (OUTLINE.md)
```

## Bắt đầu nhanh

### Desktop (core DSP — đã chạy được ngay)

```bash
pip install -r desktop/requirements.txt
python3 desktop/dtmf_core.py
# Output: encode rồi decode lại chuỗi demo "1234A*#", in ra kết quả khớp
```

Các phần còn lại của desktop (`dtmf_app.py` — GUI, `evaluate.py` — đo độ
chính xác) là stub có TODO chi tiết, xem trong từng file.

### Mobile (Flutter — skeleton)

Xem hướng dẫn chi tiết tại [`mobile/README.md`](mobile/README.md) (bao gồm
lệnh `flutter create .` và danh sách package cần dùng).

### Thuật toán & lý thuyết

Đọc [`core/SPEC.md`](core/SPEC.md) để hiểu rõ DTMF, bảng tần số, và vì sao
dùng Goertzel thay vì FFT toàn dải.

### Thực nghiệm & báo cáo

- [`experiments/README.md`](experiments/README.md) — sinh dữ liệu test, đo
  accuracy theo SNR.
- [`docs/OUTLINE.md`](docs/OUTLINE.md) — dàn ý báo cáo/slide nhóm.

## Phân công gợi ý

| Phần | Thư mục | Trạng thái |
|---|---|---|
| Thuật toán cốt lõi (Goertzel encode/decode) | `desktop/dtmf_core.py` | Đã hoàn thành, dùng chung |
| Desktop GUI | `desktop/dtmf_app.py` | Stub — cần chọn Tkinter/PyQt |
| Đánh giá độ chính xác | `desktop/evaluate.py` | Stub |
| Mobile app | `mobile/` | Stub — cần `flutter create` + port thuật toán |
| Sinh dữ liệu thử nghiệm | `experiments/generate_signals.py` | Stub |
| Báo cáo/slide | `docs/` | Dàn ý sẵn sàng, nội dung cần điền |
