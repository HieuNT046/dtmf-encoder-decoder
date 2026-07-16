"""Desktop GUI cho DTMF encode/decode.

STUB: chua chon GUI framework (Tkinter hay PyQt5/PySide6 deu duoc, xem
core/SPEC.md va README.md de biet interface cua dtmf_core).

TODO cho nguoi phu trach desktop:
  1. Chon framework GUI (Tkinter co san trong Python chuan; PyQt/PySide dep
     hon nhung can `pip install`).
  2. Man hinh Encode:
     - O nhap chuoi ky tu DTMF (0-9, A-D, *, #).
     - Nut "Encode" -> goi dtmf_core.encode(), phat am thanh (vd bang
       `sounddevice.play`) va/hoac luu ra file .wav.
  3. Man hinh Decode:
     - Nut "Chon file WAV" hoac "Ghi am tu micro".
     - Doc mau tin hieu (vd bang `scipy.io.wavfile.read` hoac `sounddevice`),
       goi dtmf_core.decode(), hien thi chuoi ky tu giai ma duoc.
  4. (Tuy chon) Hien thi truc quan pho tan / do thi tin hieu de minh hoa cho
     bao cao mon hoc.
"""

from dtmf_core import encode, decode  # noqa: F401


def main():
    raise NotImplementedError(
        "TODO: xay dung GUI (Tkinter/PyQt) goi encode()/decode() cua dtmf_core. "
        "Xem huong dan chi tiet trong docstring file nay va README.md."
    )


if __name__ == "__main__":
    main()
