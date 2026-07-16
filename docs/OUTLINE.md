# Dan y bao cao / slide - DTMF Encoder/Decoder

1. **Dat van de**
   - DTMF la gi, ung dung thuc te (dien thoai ban phim, IVR, ...).
   - Muc tieu bai tap: cai dat encode/decode DTMF tren desktop va mobile.

2. **Co so ly thuyet**
   - Bang tan so DTMF (4x4), cong thuc dual-tone.
   - Thuat toan Goertzel: vi sao chon thay vi FFT toan dai (xem
     [`../core/SPEC.md`](../core/SPEC.md) muc 3).
   - Tham so thoi gian (tone_duration, silence_duration, sample_rate) va anh
     huong cua chung.

3. **Thiet ke he thong**
   - Kien truc chung: core DSP dung chung (`desktop/dtmf_core.py`), Desktop
     app (GUI), Mobile app (Flutter).
   - So do luong du lieu: nhap ky tu -> encode -> tin hieu am thanh -> (kenh
     truyen/nhieu) -> decode -> ky tu.

4. **Ket qua thuc nghiem** (dua vao `experiments/`)
   - Do chinh xac decode theo cac muc SNR khac nhau (bang/bieu do).
   - Anh huong cua tone_duration/silence_duration (neu co thu nghiem).
   - So sanh ket qua giua ban Desktop va Mobile (neu ca hai da hoan thanh).

5. **Ket luan**
   - Uu/nhuoc diem cua phuong phap Goertzel.
   - Huong phat trien them (vd loc nhieu truoc khi decode, ho tro truyen qua
     kenh thoai that/VoIP).

6. **Phan cong thanh vien**
   - Ghi ro ai lam phan nao: core/, desktop/, mobile/, experiments/, docs/.
