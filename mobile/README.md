# DTMF Mobile App (Flutter)

Ung dung Flutter encode/decode DTMF, dung chung thuat toan Goertzel voi ban
desktop (xem [`../core/SPEC.md`](../core/SPEC.md)).

## Trang thai

| Phan | Trang thai |
|---|---|
| Core DSP (`encode`/`goertzel`/`decode`) | ✅ Da port sang Dart, co unit test |
| Loc nhieu (bandpass 650–1700 Hz) | ✅ `bandpassFilter` + co `filter` tren `decode()` |
| WAV codec (interop voi desktop) | ✅ `samplesToWav` / `wavToSamples`, 16-bit PCM 8kHz mono |
| Man hinh Encode / Decode + audio I/O | ✅ Da dung (ghi am PCM tho + phat tone) |
| Chay thu tren thiet bi that | ⬜ Can cai Android SDK / thiet bi (xem duoi) |

## Chay

```bash
cd mobile
flutter pub get
flutter test          # 15 test (core + WAV) — deu pass
flutter run           # can 1 thiet bi (Android/iOS) hoac Chrome
```

> ⚠️ Luong ghi am mic (Decode) can **thiet bi that**. Web (Chrome) chi xem duoc
> giao dien; capture PCM16 tho tren web khong day du nen decode qua mic se khong
> chinh xac. De build APK can cai Android SDK (Android Studio).

## Cau truc

```
lib/
├── main.dart                 # dieu huong 2 tab Encode/Decode
├── dtmf/
│   ├── dtmf_core.dart        # encode/goertzel/decode + bandpassFilter
│   └── wav.dart              # doc/ghi WAV PCM16 (interop desktop)
├── audio/
│   └── audio_service.dart    # ghi am PCM tho (record) + phat tone (audioplayers)
└── screens/
    ├── encode_screen.dart    # nhap chuoi -> encode -> phat / luu WAV
    └── decode_screen.dart    # ghi am / chon WAV -> (loc) -> decode -> hien ket qua
test/
├── dtmf_core_test.dart       # roundtrip, 16 ky tu, ky tu lap, goertzel, bandpass
└── wav_test.dart             # roundtrip WAV, encode->WAV->decode
```

## Package su dung

| Muc dich | Package |
|---|---|
| Ghi am PCM16 tho tu micro | `record` |
| Phat am thanh (tone da encode) | `audioplayers` |
| Luu / doc file WAV (thu muc Documents cua app) | `path_provider` |

> Man hinh Decode chon file WAV bang cach liet ke cac file `.wav` trong thu muc
> Documents cua app (khong dung `file_picker` — plugin nay chua tuong thich
> Flutter moi). De nap WAV tu desktop vao emulator/thiet bi:
>
> ```bash
> adb push signal.wav /data/data/com.example.dtmf_mobile/app_flutter/
> ```

## Quyen

- Android: `RECORD_AUDIO` (da khai bao trong `AndroidManifest.xml`).
- iOS: `NSMicrophoneUsageDescription` (da khai bao trong `Info.plist`).
