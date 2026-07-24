"""Danh gia do chinh xac cua dtmf_core.decode() duoi cac muc nhieu khac nhau.

Quy trinh: sinh bo chuoi test -> encode -> them nhieu Gaussian theo tung muc
SNR (dB) -> decode -> so voi chuoi goc -> tinh accuracy. In bang ra console
va ve bieu do accuracy theo SNR (luu PNG vao experiments/plots/).

Chay: python desktop/evaluate.py
"""

import os

import numpy as np

from dtmf_core import encode, decode, CHAR_TO_FREQS

DTMF_CHARS = list(CHAR_TO_FREQS.keys())


def add_noise(signal, snr_db, rng=None):
    """Them nhieu Gaussian vao `signal` sao cho ty le tin/nhieu = `snr_db` (dB).

    SNR(dB) = 10*log10(P_signal / P_noise). Cong suat tin hieu do truc tiep tu
    `signal`; suy ra cong suat nhieu can thiet roi sinh nhieu Gaussian tuong ung.
    """
    if rng is None:
        rng = np.random.default_rng()
    if len(signal) == 0:
        return signal
    sig_power = np.mean(signal ** 2)
    noise_power = sig_power / (10 ** (snr_db / 10))
    noise = rng.normal(0.0, np.sqrt(noise_power), size=len(signal))
    return (signal + noise).astype(np.float32)


def run_snr_sweep(test_strings, snr_levels_db, rng=None):
    """Voi moi muc SNR, encode/them nhieu/decode tung chuoi va tinh accuracy.

    Accuracy = ty le chuoi giai ma **khop tuyet doi** voi chuoi goc.
    Tra ve dict {snr_db: accuracy (0..1)}.
    """
    if rng is None:
        rng = np.random.default_rng()
    results = {}
    for snr in snr_levels_db:
        correct = sum(
            decode(add_noise(encode(s), snr, rng)) == s
            for s in test_strings
        )
        results[snr] = correct / len(test_strings)
    return results


def plot_accuracy(results, out_path):
    """Ve accuracy theo SNR va luu ra `out_path` (PNG)."""
    import matplotlib.pyplot as plt

    snrs = sorted(results)
    accs = [results[s] * 100 for s in snrs]

    plt.figure()
    plt.plot(snrs, accs, marker="o")
    plt.xlabel("SNR (dB)")
    plt.ylabel("Accuracy (%)")
    plt.title("Do chinh xac decode DTMF theo SNR")
    plt.ylim(-5, 105)
    plt.grid(True)

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    plt.savefig(out_path, dpi=120, bbox_inches="tight")
    plt.close()


def make_test_strings(count=50, length=8, rng=None):
    """Sinh `count` chuoi DTMF ngau nhien, moi chuoi `length` ky tu."""
    if rng is None:
        rng = np.random.default_rng()
    return ["".join(rng.choice(DTMF_CHARS, size=length)) for _ in range(count)]


if __name__ == "__main__":
    rng = np.random.default_rng(42)  # seed co dinh de ket qua tai lap duoc
    test_strings = make_test_strings(count=50, length=8, rng=rng)
    snr_levels = [30, 20, 15, 10, 5, 0, -5, -10]

    results = run_snr_sweep(test_strings, snr_levels, rng)

    print(f"{'SNR (dB)':>8} | {'Accuracy':>9}")
    print("-" * 21)
    for snr in snr_levels:
        print(f"{snr:>8} | {results[snr] * 100:>8.1f}%")

    out_path = os.path.join(
        os.path.dirname(__file__), "..", "experiments", "plots",
        "accuracy_vs_snr.png")
    plot_accuracy(results, out_path)
    print(f"\nDa luu bieu do: {os.path.normpath(out_path)}")
