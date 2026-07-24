# Phương án demo — DTMF Encoder/Decoder

Kịch bản demo cho buổi báo cáo, gồm 3 tình huống: **không nhiễu**, **có nhiễu
chưa lọc**, và **có nhiễu đã lọc**. Điểm nhấn là cross-check giữa Desktop
(Python) và Mobile (Flutter) để chứng minh thuật toán Goertzel dùng chung hoạt
động đúng trên cả hai nền tảng.

> Tham số chuẩn (theo [`../core/SPEC.md`](../core/SPEC.md)): sample rate 8000 Hz,
> mỗi ký tự = 200 ms tone + 50 ms lặng, frame decode 50 ms, ngưỡng biên độ 0.15,
> dải lọc bandpass đề xuất ~650–1700 Hz.

## 1. Chuẩn bị trước buổi demo (checklist)

| Mục | Nội dung |
|---|---|
| Thiết bị | Laptop chạy desktop app + điện thoại chạy mobile app; đã test **cả hai chiều** encode/decode trước |
| Loa/mic | Cả hai thiết bị đều cần đủ mic + loa (built-in là được); đã canh sẵn âm lượng + khoảng cách |
| Nguồn nhiễu | 1 loa thứ 2 (điện thoại khác/loa bluetooth) phát **nhạc/giọng nói (nhiễu broadband)** làm nhiễu nền — **không dùng nhiễu ngẫu nhiên tạo tại chỗ**, và **tránh tiếng ù tần thấp thuần** (xem ghi chú ⚠️ dưới) |
| File dự phòng | WAV "sạch" đã encode `500`; WAV "có nhiễu" đã trộn sẵn (dùng khi live demo lỗi) |
| Slide phụ | Biểu đồ độ chính xác theo SNR (đường "không lọc" vs "có lọc"); phổ tần trước/sau lọc |
| Thông số đã canh | Ghi lại: âm lượng loa (vd 60%), khoảng cách mic–loa (vd 25 cm), có dùng WAV trung gian hay ghi âm trực tiếp |

Chuỗi demo đề xuất: **`500`** (ngắn, dễ đọc kết quả; `5` = 770+1336 Hz,
`0` = 941+1336 Hz).

## 2. Phần 1 — Không nhiễu (baseline, ~2 phút)

**Mục đích:** chứng minh core + tương thích 2 nền tảng đúng trong điều kiện lý tưởng.

1. Desktop: nhập `500` → Encode → phát qua loa (nghe như tiếng "tút" bấm phím).
2. Mobile: bấm ghi âm, đưa mic gần loa desktop.
3. Mobile hiển thị kết quả decode → đối chiếu: **`500` → `500`, khớp**.
4. Chốt lời: "Điều kiện lý tưởng, không nhiễu nền. Tiếp theo kiểm tra khi có nhiễu."

*(Có thể demo thêm chiều ngược lại: Mobile encode → Desktop ghi âm & decode.)*

## 3. Phần 2 — Có nhiễu, CHƯA lọc (~2 phút)

**Mục đích:** cho thấy vấn đề thực tế — nhiễu trong dải DTMF làm decode sai/thiếu.

1. Bật nguồn nhiễu (nhạc/giọng nói) phát nền qua loa thứ 2.
2. Desktop: Encode lại `500` → phát qua loa (đồng thời với nhiễu nền).
3. Mobile: ghi âm ở chế độ **decode thường (chưa bật lọc)**.
4. Kết quả: sai hoặc thiếu ký tự (vd `5?0` hoặc chỉ ra `50`).
5. Chốt lời: "Nhiễu chồng lên dải tần DTMF khiến Goertzel nhận nhầm/bỏ sót —
   đây là lý do cần lọc trước khi decode."

## 4. Phần 3 — Có nhiễu, ĐÃ lọc (~2 phút)

**Mục đích:** chứng minh bandpass filter giải quyết vấn đề ở Phần 2.

1. **Giữ nguyên** điều kiện nhiễu nền như Phần 2 (không tắt nhạc nền).
2. Mobile: bật chế độ **decode có lọc (bandpass ~650–1700 Hz)**, ghi âm lại.
3. Kết quả: đúng lại `500`.
4. Chốt lời: "Cùng điều kiện nhiễu, chỉ khác có/không bật lọc — sau khi lọc,
   decode chính xác trở lại."

> ⚠️ Điểm mấu chốt: để giám khảo thấy rõ đây là **cùng một điều kiện nhiễu**,
> đừng tắt nhạc nền giữa Phần 2 và Phần 3.
>
> ⚠️ **Chọn đúng loại nhiễu** (đã kiểm chứng bằng mô phỏng): bộ lọc chỉ tạo
> khác biệt rõ với **nhiễu broadband** (nhạc, giọng nói, nhiễu trắng) — vì nó
> phủ năng lượng cả trong lẫn ngoài dải DTMF. Với **nhiễu tần thấp thuần**
> (tiếng ù 120/250 Hz) thì Goertzel đã tự loại, bật lọc hay không đều đúng
> 100% → **không dùng loại này để demo lọc**. Mô phỏng cho thấy chênh lệch rõ
> nhất khi biên độ nhiễu ≈ 1.5–2× tín hiệu (vd accuracy 13% → 48% khi chưa/đã
> lọc); nên canh mức nhiễu nền vào vùng "đủ mạnh để phá chưa-lọc nhưng lọc thì
> cứu được".

## 5. Phần 4 — Số liệu định lượng (~1–2 phút, dùng slide)

1. Biểu đồ độ chính xác theo SNR: 2 đường "không lọc" vs "có lọc" — chỉ ra
   đường có lọc giữ độ chính xác cao hơn ở vùng SNR thấp.
2. (Tuỳ chọn) Spectrogram/phổ FFT trước–sau lọc: phần năng lượng ngoài dải
   697–1633 Hz bị cắt bỏ.

Số liệu lấy từ [`../experiments/`](../experiments/) — chuẩn bị sẵn, không tạo tại chỗ.

## 6. Timing tổng: ~8–9 phút

| Phần | Nội dung | Thời gian |
|---|---|---|
| 1 | Baseline không nhiễu | 2 phút |
| 2 | Có nhiễu, chưa lọc | 2 phút |
| 3 | Có nhiễu, đã lọc | 2 phút |
| 4 | Số liệu SNR + spectrogram | 1–2 phút |
| — | Dự phòng/hỏi đáp | 1–2 phút |

## 7. Phương án dự phòng (nếu live demo lỗi)

Nếu ghi âm live ở Phần 2/3 không tái hiện đúng (phòng quá ồn thật, hoặc không đủ
ồn để thấy khác biệt): chuyển ngay sang **phát lại 2 file WAV đã chuẩn bị sẵn**
(1 file nhiễu chưa lọc → kết quả sai, 1 file đã lọc → kết quả đúng) và nói rõ đây
là kết quả đã kiểm chứng trước. Nên **quay sẵn 1 video** demo thành công cả 3
phần làm dự phòng cuối cùng.

## 8. Câu hỏi có thể bị hỏi (chuẩn bị trước)

- Vì sao dùng Goertzel thay vì FFT toàn dải? → xem [`../core/SPEC.md`](../core/SPEC.md) mục 3.
- Vì sao chọn dải lọc 650–1700 Hz? → bao trọn 8 tần số DTMF (697–1633 Hz) + biên an toàn.
- Điều gì xảy ra khi SNR quá thấp? → giới hạn của phương pháp; ngưỡng biên độ cố
  định 0.15 có thể cần thay bằng ngưỡng thích nghi.
- Vì sao ghi âm qua không khí chứ không truyền file? → mô phỏng đúng kênh DTMF
  thật (tone truyền qua đường thoại), "kênh truyền" ở đây là loa + không khí + mic.
