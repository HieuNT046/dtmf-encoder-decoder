# Experiments

Noi chua script sinh du lieu thu nghiem va bieu do phuc vu bao cao
(`docs/`): do chinh xac decode theo muc nhieu (SNR), so sanh tham so
tone_duration/silence_duration, v.v.

## Cach chay (sau khi cai dat generate_signals.py)

```bash
cd experiments
python3 generate_signals.py   # sinh file WAV mau vao experiments/data/
python3 ../desktop/evaluate.py  # do accuracy theo SNR, xem desktop/evaluate.py
```

## TODO

1. Hoan thanh `generate_signals.py`: sinh cac chuoi DTMF mau (sach + them
   nhieu Gaussian o nhieu muc SNR: vd 20dB, 10dB, 5dB, 0dB, -5dB), luu thanh
   file `.wav` vao `experiments/data/` (dung `scipy.io.wavfile.write`).
2. Hoan thanh `desktop/evaluate.py` de doc lai cac file nay, decode, va tinh
   ty le chinh xac.
3. Ve bieu do accuracy/SNR (matplotlib), luu anh vao `experiments/plots/`
   de dua vao bao cao `docs/`.
4. (Tuy chon) Thu nghiem thay doi `tone_duration`/`silence_duration` de xem
   anh huong den do chinh xac decode.
