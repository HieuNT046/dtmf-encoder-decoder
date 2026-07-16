"""Danh gia do chinh xac cua dtmf_core.decode() duoi cac dieu kien nhieu khac nhau.

TODO cho nguoi phu trach danh gia/thuc nghiem:
  1. Sinh mot bo chuoi ky tu test (vd ngau nhien hoac co dinh nhieu do dai).
  2. Voi moi chuoi: encode() -> them nhieu Gaussian o nhieu muc SNR (dB) khac
     nhau -> decode() -> so sanh voi chuoi goc.
  3. Tinh ty le chinh xac (accuracy) tren tung muc SNR, in bang hoac xuat CSV.
  4. (Tuy chon) Ve bieu do accuracy theo SNR bang matplotlib, luu vao
     experiments/ de dua vao bao cao (docs/).

Ham goi y (chua cai dat):
    def add_noise(signal, snr_db): ...
    def run_snr_sweep(test_strings, snr_levels_db): ...
"""

from dtmf_core import encode, decode  # noqa: F401


def add_noise(signal, snr_db):
    raise NotImplementedError("TODO: them nhieu Gaussian vao `signal` theo `snr_db`.")


def run_snr_sweep(test_strings, snr_levels_db):
    raise NotImplementedError(
        "TODO: voi moi snr_db trong snr_levels_db, encode/them nhieu/decode "
        "tung chuoi trong test_strings roi tinh accuracy."
    )


if __name__ == "__main__":
    raise NotImplementedError("TODO: goi run_snr_sweep() voi bo du lieu test va in ket qua.")
