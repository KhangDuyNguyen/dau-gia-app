# 🚀 Quick Start - Chạy App Đấu Giá

## ⚡ Chạy nhanh (3 bước)

### Bước 1: Setup
```bash
./setup_and_run.sh
```

### Bước 2: Mở device
**iOS:**
```bash
open -a Simulator
```

**Android:**
```bash
flutter emulators --launch <tên-emulator>
```

### Bước 3: Chạy
```bash
flutter run
```

---

## 📱 Platform Support

### ✅ iOS
- iOS Simulator (macOS)
- iPhone thật (kết nối USB)

### ✅ Android  
- Android Emulator
- Android device thật (USB debugging)

---

## ⚠️ Lưu ý quan trọng

### App sẽ compile nhưng CHƯA kết nối Firebase thật

Hiện tại app dùng file config mẫu nên:
- ✅ Compile và chạy được
- ✅ Thấy UI đầy đủ
- ❌ Không đăng nhập được
- ❌ Không load dữ liệu từ Firestore
- ❌ Không đặt giá được

### Để test đầy đủ chức năng:

Cần 3 files từ Khang:
1. `lib/firebase_options.dart` (config thật cho cả iOS + Android)
2. `android/app/google-services.json` (Android)
3. `ios/Runner/GoogleService-Info.plist` (iOS)

Copy 3 files này vào đúng vị trí → Chạy lại app → Mọi chức năng hoạt động!

---

## 🧪 Test Module BIDDING

Sau khi có file Firebase thật:

### Test case 1: Đặt giá đơn
1. Đăng nhập
2. Vào phiên đấu giá active
3. Nhấn nút "Đặt nhanh"
4. ✅ Giá được cập nhật

### Test case 2: Real-time (2 devices)
1. Mở iOS Simulator + Android Emulator
2. Đăng nhập 2 user khác nhau
3. Cả 2 vào cùng phiên
4. iOS đặt giá
5. ✅ Android thấy ngay!

Xem chi tiết: `docs/TESTING_BIDDING.md`

---

## 🔧 Troubleshooting

### App không compile
```bash
flutter clean
flutter pub get
flutter run
```

### iOS: "No devices found"
```bash
open -a Simulator
# Đợi Simulator mở
flutter devices
flutter run
```

### Android: "No devices found"
```bash
flutter emulators
flutter emulators --launch <tên>
flutter run
```

### Lỗi: "FirebaseOptions cannot be null"
```bash
# File firebase_options.dart bị mất
cp lib/firebase_options.example.dart lib/firebase_options.dart
```

---

## 📂 Project Structure

```
lib/
├── features/
│   ├── bidding/          ← Module BIDDING (Dưỡng)
│   │   └── widgets/
│   │       ├── bid_panel.dart
│   │       ├── bid_history_list.dart
│   │       └── countdown_timer.dart
│   ├── auction/          ← Module AUCTION (Đạt)
│   └── auth/             ← Module AUTH (Khang)
├── services/
│   └── firebase/
│       └── firebase_bid_service.dart  ← Bidding service
├── providers/
│   └── bid_provider.dart  ← Bidding state
└── models/
    └── bid_model.dart

docs/
├── TESTING_BIDDING.md    ← Testing guide
└── IOS_ANDROID_SYNC.md   ← Sync guide

ios/                      ← iOS platform
android/                  ← Android platform
```

---

## ✨ Features Implemented

### Module BIDDING (Complete)
- ✅ Transaction-based bid placement
- ✅ Real-time updates (iOS ↔ Android)
- ✅ Countdown timer với auto-close
- ✅ Bid history list
- ✅ Quick bid + manual input
- ✅ Error handling (Vietnamese)
- ✅ Loading states
- ✅ Validation rules (5 rules)

---

## 🎯 Next Steps

1. **Lấy file Firebase từ Khang**
2. **Test đầy đủ chức năng**
3. **Push code lên GitHub** (sau khi được add collaborator)
4. **Tạo Pull Request**

---

## 📞 Contact

- **Dưỡng** - Module BIDDING
- **Khang** - Firebase setup, trưởng nhóm
- **Đạt** - Module AUCTION (integration)
