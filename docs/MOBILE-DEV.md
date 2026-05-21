# Chạy CarCost trên điện thoại (Android / iOS)

## Android (khuyến nghị trên Windows)

### 1. Sửa `flutter doctor` (một lần)

Trong **Android Studio** → **Settings** → **Languages & Frameworks** → **Android SDK** → tab **SDK Tools**:

- Bật **Android SDK Command-line Tools (latest)**
- Apply

Trong terminal:

```powershell
flutter doctor --android-licenses
# nhấn y cho từng license

flutter doctor
```

### 2. Điện thoại thật (USB)

1. Trên điện thoại: **Cài đặt** → **Giới thiệu** → nhấn 7 lần **Số bản dựng** → bật **Tùy chọn nhà phát triển**
2. Bật **Gỡ lỗi USB**
3. Cắm cáp USB, chấp nhận "Cho phép gỡ lỗi USB"
4. Kiểm tra:

```powershell
cd app
flutter devices
```

Phải thấy thiết bị Android (không phải chỉ `windows` / `chrome`).

### 3. Emulator

```powershell
flutter emulators
flutter emulators --launch Pixel_8_API_35
# đợi emulator mở xong
flutter devices
```

### 4. Chạy app

```powershell
cd D:\Users\DinhHoa\PersonalProjects\CarCost\app
flutter pub get
flutter run -d android
```

Hoặc từ thư mục gốc:

```powershell
.\scripts\run-mobile.ps1
```

Trong **VS Code / Cursor**: chọn cấu hình **CarCost (Android)** hoặc **CarCost (mobile auto)** rồi F5.

---

## iOS

Cần **macOS** + **Xcode** + Apple ID (miễn phí cho dev).

```bash
cd app
flutter pub get
cd ios && pod install && cd ..
flutter run -d ios
```

---

## Lưu ý

| Nền tảng | Lệnh | Yêu cầu |
|----------|------|---------|
| Android | `flutter run -d android` | SDK + cmdline-tools + thiết bị/emulator |
| iOS | `flutter run -d ios` | macOS + Xcode |
| Windows | `flutter run -d windows` | Visual Studio C++ |
| Chrome | `flutter run -d chrome` | Chỉ test UI (storage web) |

**CarCost production** nhắm **Android + iOS** (SQLite đầy đủ). Web/Windows dùng để dev nhanh.

Package: `com.dinhhoa.carcost`
