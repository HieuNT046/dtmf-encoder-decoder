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

### Desktop GUI (Tkinter)

```bash
pip install -r desktop/requirements.txt
python3 desktop/dtmf_app.py
```

Ứng dụng gồm 3 chức năng: **Encode** (nhập chuỗi → phát âm / lưu WAV),
**Decode** (chọn file WAV → giải mã), **Ghi âm** (thu từ micro → giải mã).

Phần `evaluate.py` (đo độ chính xác theo SNR) vẫn là stub có TODO chi tiết,
xem trong file.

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

## Quy trình làm việc nhóm (Git workflow)

Branch `main` được bảo vệ: **không push thẳng lên `main`**, mọi thay đổi
phải qua branch riêng + Pull Request.

1. Tạo branch mới từ `main` cho phần việc của mình:

   ```bash
   git checkout main && git pull
   git checkout -b feature/ten-tinh-nang   # vd: feature/desktop-gui
   ```

2. Code, commit, rồi push branch lên GitHub:

   ```bash
   git push origin feature/ten-tinh-nang
   ```

3. Lên GitHub tạo **Pull Request** vào `main`, đợi ít nhất **1 thành viên
   review/approve** rồi mới bấm Merge.

Quy tắc trên `main`:
- ❌ Không push trực tiếp (phải qua Pull Request)
- ❌ Không force push
- ❌ Không xóa branch `main`

Gợi ý đặt tên branch: `feature/<phần-việc>` (tính năng mới),
`fix/<lỗi>` (sửa lỗi), `docs/<tài-liệu>` (báo cáo/tài liệu).

## Phân công gợi ý

| Phần | Thư mục | Trạng thái |
|---|---|---|
| Thuật toán cốt lõi (Goertzel encode/decode) | `desktop/dtmf_core.py` | Đã hoàn thành, dùng chung |
| Desktop GUI | `desktop/dtmf_app.py` | Stub — cần chọn Tkinter/PyQt |
| Đánh giá độ chính xác | `desktop/evaluate.py` | Stub |
| Mobile app | `mobile/` | Stub — cần `flutter create` + port thuật toán |
| Sinh dữ liệu thử nghiệm | `experiments/generate_signals.py` | Stub |
| Báo cáo/slide | `docs/` | Dàn ý sẵn sàng, nội dung cần điền |
