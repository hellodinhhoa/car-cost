# CarCost

Ứng dụng mobile miễn phí ước tính **tổng chi phí sở hữu xe** (mua + vận hành) cho thị trường Việt Nam.

- **Android** + **iOS** (một codebase Flutter)
- Offline-first: danh mục xe có sẵn, lưu kịch bản so sánh trên máy
- Số liệu mang tính **tham khảo**, người dùng có thể chỉnh mọi khoản mục

## Yêu cầu

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+
- **Android**: Android Studio + SDK + thiết bị USB hoặc emulator — xem [docs/MOBILE-DEV.md](docs/MOBILE-DEV.md)
- **iOS**: macOS + Xcode (build/run trên iPhone)

## Chạy trên điện thoại (khuyến nghị)

```bash
cd app
flutter pub get
flutter devices          # phải thấy android hoặc ios
flutter run -d android   # hoặc: flutter run -d <device-id>
```

PowerShell (tự chọn thiết bị mobile):

```powershell
.\scripts\run-mobile.ps1
```

Cursor/VS Code: **Run and Debug** → **CarCost (Android)** hoặc **CarCost (mobile auto)**.

Chi tiết sửa `flutter doctor`, USB debugging, emulator: **[docs/MOBILE-DEV.md](docs/MOBILE-DEV.md)**.

## Chạy trên nền khác (tùy chọn)

```bash
cd app
flutter run -d chrome     # test UI trên trình duyệt
flutter run -d windows    # cần Visual Studio (Desktop C++)
```

## Test

```bash
cd app
flutter test
```

## Cấu trúc

```
CarCost/
├── app/                 # Flutter project
│   ├── lib/
│   │   ├── core/
│   │   ├── data/        # SQLite (mobile), prefs (web)
│   │   ├── domain/
│   │   └── presentation/
│   ├── android/
│   ├── ios/
│   └── assets/data/
├── docs/
└── scripts/run-mobile.ps1
```

## Package

`com.dinhhoa.carcost`

## License

MIT
