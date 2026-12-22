# 🔥 Firebase đã sẵn sàng!

**Người setup:** Dưỡng  
**Ngày hoàn thành:** $(date +"%d/%m/%Y")  
**Project ID:** `dau-gia-app-23d60`

## ✅ Đã cài đặt xong

- ✅ **Firebase Project** đã tạo
- ✅ **Authentication** đã bật (Email/Password)
- ✅ **Firestore Database** đã tạo (asia-southeast1)
- ✅ **Security Rules** đã upload
- ✅ **Android & iOS** đã đăng ký
- ✅ **Config files** đã tạo

## 📱 Console Firebase

Truy cập: https://console.firebase.google.com/project/dau-gia-app-23d60

## 👥 Hướng dẫn cho team (Khang, Đạt, Hoàng)

### Bước 1: Lấy file config từ Dưỡng
Dưỡng đã chuẩn bị sẵn các file config trong folder:
```
~/Desktop/firebase-config-dau-gia-app/
```

**Nội dung folder:**
- `google-services.json` (Android)
- `GoogleService-Info.plist` (iOS)
- `HUONG_DAN_SU_DUNG.md` (hướng dẫn chi tiết)

### Bước 2: Chạy lệnh để tạo firebase_options.dart
Mỗi người chạy lệnh này trên máy mình:
```bash
flutterfire configure --project=dau-gia-app-23d60 --platforms=android,ios --yes
```

**Lưu ý:** Nếu chưa cài flutterfire CLI:
```bash
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
```

### Bước 3: Tạo dữ liệu test

#### **Khang** - Tạo user test
1. Vào Firebase Console → Authentication
2. Thêm vài user test với email/password
3. Copy UID của user để dùng cho auction

#### **Đạt** - Tạo auction test  
1. Vào Firebase Console → Firestore Database
2. Tạo collection `auctions` với các field theo schema
3. Điền dữ liệu auction test (title, currentPrice, startTime, endTime...)

#### **Hoàng** - Test profile features
1. Dùng user test của Khang để login
2. Test các tính năng profile
3. Kiểm tra Firestore có lưu đúng data không

## 🎯 Phân công module

| Người | Module | Status |
|-------|--------|--------|
| Dưỡng | BIDDING + Firebase Setup | ✅ Done |
| Khang | AUTH | 🔄 In Progress |
| Đạt | AUCTION | 🔄 In Progress |
| Hoàng | PROFILE | 🔄 In Progress |

## 📚 Tài liệu tham khảo

- **Setup chi tiết:** `FIREBASE_SETUP_GUIDE_DUONG.md`
- **Testing BIDDING:** `docs/TESTING_BIDDING.md`
- **Contribution report:** `DUONG_CONTRIBUTION.md`
- **Quick start:** `docs/QUICK_START.md`

## 🐛 Nếu gặp lỗi

1. **Lỗi Firebase không kết nối:**
   - Kiểm tra `lib/firebase_options.dart` đã tạo chưa
   - Chạy lại `flutterfire configure`

2. **Lỗi build Android:**
   - Kiểm tra `android/app/google-services.json` có chưa
   - Sync Gradle lại

3. **Lỗi build iOS:**
   - Kiểm tra `ios/Runner/GoogleService-Info.plist` có chưa
   - Chạy `pod install` trong thư mục `ios/`

## 💬 Liên hệ

Nếu có vấn đề gì về Firebase, nhắn Dưỡng nhé! 🚀
