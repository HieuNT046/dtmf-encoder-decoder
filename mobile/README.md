# DTMF Mobile App (Flutter)

Chưa chạy `flutter create` trong thư mục này (mới chỉ có skeleton
`lib/dtmf/dtmf_core.dart`). Người phụ trách mobile cần:

## 1. Khởi tạo project Flutter

```bash
cd mobile
flutter create . --project-name dtmf_mobile
```

Lệnh này sẽ tự sinh `pubspec.yaml`, `android/`, `ios/`, `lib/main.dart`, ...
mà không xóa `lib/dtmf/dtmf_core.dart` đã có sẵn (Flutter chỉ bổ sung file
còn thiếu).

## 2. Package cần thêm vào `pubspec.yaml`

| Mục đích | Package gợi ý |
|---|---|
| Ghi âm từ microphone | `record` hoặc `flutter_sound` |
| Phát âm thanh (tone đã encode) | `audioplayers` hoặc `just_audio` |
| Đọc/ghi file WAV | `flutter_sound` (có hỗ trợ PCM/WAV) |

## 3. Cấu trúc đề xuất

```
mobile/
├── lib/
│   ├── main.dart              # entry point, điều hướng 2 màn hình Encode/Decode
│   ├── dtmf/
│   │   └── dtmf_core.dart     # port thuật toán từ desktop/dtmf_core.py (ĐÃ CÓ SKELETON)
│   └── screens/
│       ├── encode_screen.dart # nhập chuỗi -> encode() -> phát âm thanh/lưu file
│       └── decode_screen.dart # ghi âm/chọn file -> decode() -> hiển thị kết quả
```

## 4. Việc cần làm (TODO)

1. Port `encode()`, `goertzel()`, `decode()` trong `lib/dtmf/dtmf_core.dart`
   theo đúng công thức tại [`../core/SPEC.md`](../core/SPEC.md) và đối chiếu
   kết quả với bản Python tham chiếu tại
   [`../desktop/dtmf_core.py`](../desktop/dtmf_core.py) (cùng input phải ra
   cùng kết quả).
2. Xây 2 màn hình Encode/Decode như cấu trúc đề xuất ở trên.
3. (Tùy chọn) Test trên cả Android và iOS nếu có thiết bị/simulator.
