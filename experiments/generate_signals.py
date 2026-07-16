"""Sinh du lieu thu nghiem (WAV sach + WAV co nhieu o nhieu muc SNR) cho DTMF.

TODO:
  1. Dinh nghia mot bo chuoi ky tu test (vd ["1234A*#", "0000", "D#*1"]).
  2. Voi moi chuoi: goi desktop/dtmf_core.py::encode() de sinh tin hieu sach,
     luu vao experiments/data/<chuoi>_clean.wav.
  3. Voi moi muc SNR trong vd [20, 10, 5, 0, -5] (dB): them nhieu Gaussian
     (xem desktop/evaluate.py::add_noise, can cai dat truoc), luu vao
     experiments/data/<chuoi>_snr<snr>dB.wav.
  4. Dung scipy.io.wavfile.write de ghi file WAV tu numpy array cua encode().
"""

import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "desktop"))

from dtmf_core import encode  # noqa: E402

TEST_STRINGS = ["1234A*#", "0000", "D#*1"]
SNR_LEVELS_DB = [20, 10, 5, 0, -5]
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "data")


def main():
    raise NotImplementedError(
        "TODO: sinh file WAV sach + WAV co nhieu vao OUTPUT_DIR cho tung "
        "chuoi trong TEST_STRINGS va tung muc SNR trong SNR_LEVELS_DB."
    )


if __name__ == "__main__":
    main()
