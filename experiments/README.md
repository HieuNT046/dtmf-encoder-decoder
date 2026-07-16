# Experiments

Nơi chứa script sinh dữ liệu thử nghiệm và biểu đồ phục vụ báo cáo
(`docs/`): độ chính xác decode theo mức nhiễu (SNR), so sánh tham số
tone_duration/silence_duration, v.v.

## Cách chạy (sau khi cài đặt generate_signals.py)

```bash
cd experiments
python3 generate_signals.py     # sinh file WAV mẫu vào experiments/data/
python3 ../desktop/evaluate.py  # đo accuracy theo SNR, xem desktop/evaluate.py
```

## TODO

1. Hoàn thành `generate_signals.py`: sinh các chuỗi DTMF mẫu (sạch + thêm
   nhiễu Gaussian ở nhiều mức SNR: vd 20dB, 10dB, 5dB, 0dB, -5dB), lưu thành
   file `.wav` vào `experiments/data/` (dùng `scipy.io.wavfile.write`).
2. Hoàn thành `desktop/evaluate.py` để đọc lại các file này, decode, và tính
   tỷ lệ chính xác.
3. Vẽ biểu đồ accuracy/SNR (matplotlib), lưu ảnh vào `experiments/plots/`
   để đưa vào báo cáo `docs/`.
4. (Tùy chọn) Thử nghiệm thay đổi `tone_duration`/`silence_duration` để xem
   ảnh hưởng đến độ chính xác decode.
