"""Desktop GUI (Tkinter) cho DTMF encode/decode.

Chi chua GUI + I/O; moi xu ly tin hieu goi tu dtmf_core (encode/decode).
Ba nhom chuc nang:
  1. Encode  : nhap chuoi -> phat am (sounddevice) va/hoac luu file WAV.
  2. Decode  : chon file WAV -> giai ma ra chuoi ky tu.
  3. Ghi am  : thu am tu micro trong N giay -> giai ma.

Chay: python desktop/dtmf_app.py  (can: pip install -r desktop/requirements.txt)
"""

import tkinter as tk
from tkinter import filedialog, messagebox, ttk

import numpy as np
from scipy.io import wavfile

from dtmf_core import encode, decode, SAMPLE_RATE


# ---------------------------------------------------------------------------
# Helper thuan I/O (tach side-effect khoi tinh toan DSP)
# ---------------------------------------------------------------------------

def normalize(signal):
    """Chuan hoa bien do ve max=1 (khop gia dinh cua AMPLITUDE_THRESHOLD)."""
    peak = np.max(np.abs(signal)) if len(signal) else 0.0
    if peak == 0.0:
        return signal.astype(np.float32)
    return (signal / peak).astype(np.float32)


def save_wav(path, signal, sample_rate=SAMPLE_RATE):
    """Ghi tin hieu float [-1, 1] ra file WAV 16-bit."""
    pcm16 = np.clip(signal, -1.0, 1.0)
    pcm16 = (pcm16 * 32767).astype(np.int16)
    wavfile.write(path, sample_rate, pcm16)


def load_wav(path):
    """Doc file WAV -> (samples_float_chuan_hoa, sample_rate).

    Stereo -> mono (trung binh 2 kenh). Sample rate cua file duoc tra ve
    nguyen ven de truyen dung vao decode(samples, sample_rate=fs).
    """
    fs, data = wavfile.read(path)

    # Chuyen ve float theo dtype goc
    if np.issubdtype(data.dtype, np.integer):
        data = data.astype(np.float32) / np.iinfo(data.dtype).max
    else:
        data = data.astype(np.float32)

    if data.ndim == 2:  # stereo -> mono
        data = data.mean(axis=1)

    return normalize(data), fs


# ---------------------------------------------------------------------------
# GUI
# ---------------------------------------------------------------------------

class DtmfApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("DTMF Encoder / Decoder")
        self.resizable(False, False)

        self._last_signal = None  # tin hieu encode gan nhat (de luu WAV)

        self._build_encode_frame()
        self._build_decode_frame()
        self._build_record_frame()

    # -- Encode ------------------------------------------------------------
    def _build_encode_frame(self):
        frame = ttk.LabelFrame(self, text="Encode")
        frame.grid(row=0, column=0, padx=10, pady=8, sticky="ew")

        ttk.Label(frame, text="Chuoi DTMF (0-9, A-D, *, #):").grid(
            row=0, column=0, columnspan=3, sticky="w", padx=6, pady=(6, 0))

        self.encode_var = tk.StringVar(value="1234A*#")
        ttk.Entry(frame, textvariable=self.encode_var, width=30).grid(
            row=1, column=0, columnspan=3, padx=6, pady=6, sticky="ew")

        ttk.Button(frame, text="Phat am", command=self.on_play).grid(
            row=2, column=0, padx=6, pady=(0, 8))
        ttk.Button(frame, text="Luu WAV", command=self.on_save).grid(
            row=2, column=1, padx=6, pady=(0, 8))

    def _encode_current(self):
        """encode() chuoi dang nhap; tra None + bao loi neu ky tu sai."""
        try:
            signal = encode(self.encode_var.get())
        except ValueError as e:
            messagebox.showerror("Ky tu khong hop le", str(e))
            return None
        if len(signal) == 0:
            messagebox.showwarning("Trong", "Hay nhap it nhat mot ky tu.")
            return None
        return signal

    def on_play(self):
        signal = self._encode_current()
        if signal is None:
            return
        self._last_signal = signal
        try:
            import sounddevice as sd
            sd.play(signal, SAMPLE_RATE)
        except Exception as e:  # noqa: BLE001 - hien loi ra UI, khong crash
            messagebox.showerror("Loi phat am", str(e))

    def on_save(self):
        signal = self._encode_current()
        if signal is None:
            return
        path = filedialog.asksaveasfilename(
            defaultextension=".wav",
            filetypes=[("WAV audio", "*.wav")])
        if not path:
            return
        try:
            save_wav(path, signal)
        except Exception as e:  # noqa: BLE001
            messagebox.showerror("Loi luu file", str(e))
            return
        messagebox.showinfo("Da luu", f"Da luu WAV:\n{path}")

    # -- Decode tu file WAV ------------------------------------------------
    def _build_decode_frame(self):
        frame = ttk.LabelFrame(self, text="Decode tu file WAV")
        frame.grid(row=1, column=0, padx=10, pady=8, sticky="ew")

        ttk.Button(frame, text="Chon file WAV...", command=self.on_decode_file).grid(
            row=0, column=0, padx=6, pady=6)

        self.decode_result = tk.StringVar(value="(chua co ket qua)")
        ttk.Label(frame, text="Ket qua:").grid(row=1, column=0, sticky="w", padx=6)
        ttk.Label(frame, textvariable=self.decode_result,
                  font=("TkDefaultFont", 11, "bold")).grid(
            row=2, column=0, sticky="w", padx=6, pady=(0, 8))

    def on_decode_file(self):
        path = filedialog.askopenfilename(filetypes=[("WAV audio", "*.wav")])
        if not path:
            return
        try:
            samples, fs = load_wav(path)
            digits = decode(samples, sample_rate=fs)
        except Exception as e:  # noqa: BLE001
            messagebox.showerror("Loi giai ma", str(e))
            return
        self.decode_result.set(digits or "(khong nhan duoc ky tu)")

    # -- Ghi am micro ------------------------------------------------------
    def _build_record_frame(self):
        frame = ttk.LabelFrame(self, text="Ghi am micro -> decode")
        frame.grid(row=2, column=0, padx=10, pady=8, sticky="ew")

        ttk.Label(frame, text="Thoi luong (giay):").grid(
            row=0, column=0, sticky="w", padx=6, pady=(6, 0))
        self.record_secs = tk.StringVar(value="3")
        ttk.Entry(frame, textvariable=self.record_secs, width=6).grid(
            row=0, column=1, sticky="w", padx=6, pady=(6, 0))

        ttk.Button(frame, text="Ghi am", command=self.on_record).grid(
            row=1, column=0, padx=6, pady=6, sticky="w")

        self.record_result = tk.StringVar(value="(chua co ket qua)")
        ttk.Label(frame, text="Ket qua:").grid(row=2, column=0, sticky="w", padx=6)
        ttk.Label(frame, textvariable=self.record_result,
                  font=("TkDefaultFont", 11, "bold")).grid(
            row=3, column=0, columnspan=2, sticky="w", padx=6, pady=(0, 8))

    def on_record(self):
        try:
            secs = float(self.record_secs.get())
            if secs <= 0:
                raise ValueError
        except ValueError:
            messagebox.showerror("Sai gia tri", "Thoi luong phai la so giay > 0.")
            return
        try:
            import sounddevice as sd
            recording = sd.rec(int(secs * SAMPLE_RATE),
                               samplerate=SAMPLE_RATE, channels=1)
            sd.wait()
            samples = normalize(recording.flatten())
            digits = decode(samples, sample_rate=SAMPLE_RATE)
        except Exception as e:  # noqa: BLE001
            messagebox.showerror("Loi ghi am", str(e))
            return
        self.record_result.set(digits or "(khong nhan duoc ky tu)")


def main():
    DtmfApp().mainloop()


if __name__ == "__main__":
    main()
