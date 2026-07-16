# DTMF Mobile App (Flutter)

Chua chay `flutter create` trong thu muc nay (moi trong nay chi co skeleton
`lib/dtmf/dtmf_core.dart`). Nguoi phu trach mobile can:

## 1. Khoi tao project Flutter

```bash
cd mobile
flutter create . --project-name dtmf_mobile
```

Lenh nay se tu sinh `pubspec.yaml`, `android/`, `ios/`, `lib/main.dart`, ...
ma khong xoa `lib/dtmf/dtmf_core.dart` da co san (Flutter chi bo sung file
con thieu).

## 2. Package can them vao `pubspec.yaml`

| Muc dich | Package goi y |
|---|---|
| Ghi am tu microphone | `record` hoac `flutter_sound` |
| Phat am thanh (tone da encode) | `audioplayers` hoac `just_audio` |
| Doc/ghi file WAV | `flutter_sound` (co ho tro PCM/WAV) |

## 3. Cau truc de xuat

```
mobile/
├── lib/
│   ├── main.dart              # entry point, dieu huong 2 man hinh Encode/Decode
│   ├── dtmf/
│   │   └── dtmf_core.dart     # port thuat toan tu desktop/dtmf_core.py (DA CO SKELETON)
│   └── screens/
│       ├── encode_screen.dart # nhap chuoi -> encode() -> phat am thanh/luu file
│       └── decode_screen.dart # ghi am/chon file -> decode() -> hien thi ket qua
```

## 4. Viec can lam (TODO)

1. Port `encode()`, `goertzel()`, `decode()` trong `lib/dtmf/dtmf_core.dart`
   theo dung cong thuc tai [`../core/SPEC.md`](../core/SPEC.md) va doi chieu
   ket qua voi ban Python tham chieu tai
   [`../desktop/dtmf_core.py`](../desktop/dtmf_core.py) (cung input phai ra
   cung ket qua).
2. Xay 2 man hinh Encode/Decode nhu cau truc de xuat o tren.
3. (Tuy chon) Test tren ca Android va iOS neu co thiet bi/simulator.
