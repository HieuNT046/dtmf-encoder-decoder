# Dàn ý báo cáo / slide — DTMF Encoder/Decoder

1. **Đặt vấn đề**
   - DTMF là gì, ứng dụng thực tế (điện thoại bàn phím, IVR, ...).
   - Mục tiêu bài tập: cài đặt encode/decode DTMF trên desktop và mobile.

2. **Cơ sở lý thuyết**
   - Bảng tần số DTMF (4x4), công thức dual-tone.
   - Thuật toán Goertzel: vì sao chọn thay vì FFT toàn dải (xem
     [`../core/SPEC.md`](../core/SPEC.md) mục 3).
   - Tham số thời gian (tone_duration, silence_duration, sample_rate) và ảnh
     hưởng của chúng.

3. **Thiết kế hệ thống**
   - Kiến trúc chung: core DSP dùng chung (`desktop/dtmf_core.py`), Desktop
     app (GUI), Mobile app (Flutter).
   - Sơ đồ luồng dữ liệu: nhập ký tự -> encode -> tín hiệu âm thanh -> (kênh
     truyền/nhiễu) -> decode -> ký tự.

4. **Kết quả thực nghiệm** (dựa vào `experiments/`)
   - Độ chính xác decode theo các mức SNR khác nhau (bảng/biểu đồ).
   - Ảnh hưởng của tone_duration/silence_duration (nếu có thử nghiệm).
   - So sánh kết quả giữa bản Desktop và Mobile (nếu cả hai đã hoàn thành).

5. **Kết luận**
   - Ưu/nhược điểm của phương pháp Goertzel.
   - Hướng phát triển thêm (vd lọc nhiễu trước khi decode, hỗ trợ truyền qua
     kênh thoại thật/VoIP).

6. **Phân công thành viên**
   - Ghi rõ ai làm phần nào: core/, desktop/, mobile/, experiments/, docs/.
