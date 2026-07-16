# dtmf-encoder-decoder

DTMF (Dual-Tone Multi-Frequency) encode/decode — bai tap nhom mon Xu ly tin
hieu so. Trien khai tren Desktop (Python) va Mobile (Flutter), dung chung
mot thuat toan cot loi (Goertzel).

## Cau truc thu muc

```
.
├── core/           # dac ta thuat toan DTMF + Goertzel (SPEC.md)
├── desktop/        # dtmf_core.py (da chay duoc), dtmf_app.py, evaluate.py
├── mobile/         # Flutter app (skeleton, xem mobile/README.md)
├── experiments/    # sinh du lieu test, do SNR/accuracy, bieu do
└── docs/           # dan y bao cao/slide (OUTLINE.md)
```

## Bat dau nhanh

### Desktop (core DSP — da chay duoc ngay)

```bash
pip install -r desktop/requirements.txt
python3 desktop/dtmf_core.py
# Output: encode roi decode lai chuoi demo "1234A*#", in ra ket qua khop
```

Cac phan con lai cua desktop (`dtmf_app.py` — GUI, `evaluate.py` — do do
chinh xac) la stub co TODO chi tiet, xem trong tung file.

### Mobile (Flutter — skeleton)

Xem huong dan chi tiet tai [`mobile/README.md`](mobile/README.md) (bao gom
lenh `flutter create .` va danh sach package can dung).

### Thuat toan & ly thuyet

Doc [`core/SPEC.md`](core/SPEC.md) de hieu ro DTMF, bang tan so, va vi sao
dung Goertzel thay vi FFT toan dai.

### Thuc nghiem & bao cao

- [`experiments/README.md`](experiments/README.md) — sinh du lieu test, do
  accuracy theo SNR.
- [`docs/OUTLINE.md`](docs/OUTLINE.md) — dan y bao cao/slide nhom.

## Phan cong goi y

| Phan | Thu muc | Trang thai |
|---|---|---|
| Thuat toan cot loi (Goertzel encode/decode) | `desktop/dtmf_core.py` | Da hoan thanh, dung chung |
| Desktop GUI | `desktop/dtmf_app.py` | Stub — can chon Tkinter/PyQt |
| Danh gia do chinh xac | `desktop/evaluate.py` | Stub |
| Mobile app | `mobile/` | Stub — can `flutter create` + port thuat toan |
| Sinh du lieu thu nghiem | `experiments/generate_signals.py` | Stub |
| Bao cao/slide | `docs/` | Dan y san sang, noi dung can dien |
