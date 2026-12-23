# 🔥 HƯỚNG DẪN SETUP FIREBASE - DƯỠNG

**Người thực hiện:** Dưỡng  
**Mục đích:** Tạo Firebase project cho nhóm để test module BIDDING

---

## 📋 CHECKLIST

- [ ] Tạo Firebase project
- [ ] Bật Authentication (Email + Phone)
- [ ] Tạo Firestore database
- [ ] Upload Firestore rules
- [ ] Cài flutterfire CLI
- [ ] Chạy flutterfire configure
- [ ] Lấy SHA-1/SHA-256
- [ ] Add fingerprints vào Firebase
- [ ] Download files và share với nhóm
- [ ] Test app

---

## BƯỚC 1: TẠO FIREBASE PROJECT (5 phút)

### 1.1. Truy cập Firebase Console
```
Mở: https://console.firebase.google.com
Đăng nhập bằng Google account
```

### 1.2. Create Project
```
1. Click "Create a project"
2. Project name: dau-gia-app-hutech
3. Continue
4. Disable Google Analytics (không cần)
5. Create project
6. Chờ 30 giây...
7. Continue
```

### 1.3. Ghi lại Project ID
```
Vào Project settings (biểu tượng bánh răng bên trái)
→ General
→ Ghi lại "Project ID" (ví dụ: dau-gia-app-hutech-a1b2c)
```

**✅ CHECKPOINT 1:** Bạn có Project ID chưa?

---

## BƯỚC 2: BẬT AUTHENTICATION (5 phút)

### 2.1. Bật Email/Password
```
1. Menu trái: Build → Authentication
2. Click "Get started"
3. Tab "Sign-in method"
4. Click "Email/Password"
5. Enable công tắc đầu tiên (Email/Password)
6. Click "Save"
```

### 2.2. Bật Phone Authentication
```
1. Vẫn ở tab "Sign-in method"
2. Click "Phone"
3. Click "Enable"
4. Click "Save"
```

### 2.3. Thêm số điện thoại test (quan trọng!)
```
1. Scroll xuống "Phone numbers for testing"
2. Click "Add phone number"
3. Phone number: +84900000001
4. Test code: 123456
5. Click "Add"
```

**Giải thích:** Số này dùng để test trên máy ảo không tốn SMS thật.

### 2.4. Đổi ngôn ngữ email sang Tiếng Việt
```
1. Tab "Templates"
2. Click biểu tượng ngôn ngữ (🌐)
3. Chọn "Vietnamese"
4. Click "Save"
```

**✅ CHECKPOINT 2:** Authentication đã enable Email + Phone?

---

## BƯỚC 3: TẠO FIRESTORE DATABASE (5 phút)

### 3.1. Tạo database
```
1. Menu trái: Build → Firestore Database
2. Click "Create database"
3. Location: asia-southeast1 (Singapore)
   ⚠️ QUAN TRỌNG: Không thể đổi sau này!
4. Chọn "Start in production mode"
5. Click "Create"
6. Chờ 1-2 phút...
```

### 3.2. Upload Firestore Rules
```
1. Vẫn ở Firestore Database
2. Tab "Rules"
3. Xóa hết nội dung cũ
4. Mở file: /Users/tranduong/Downloads/dau-gia-app-main/firestore.rules
5. Copy toàn bộ nội dung
6. Paste vào Firebase Console
7. Click "Publish"
```

**✅ CHECKPOINT 3:** Firestore Database đã tạo xong?

---

## BƯỚC 4: CÀI FLUTTERFIRE CLI (3 phút)

### 4.1. Activate flutterfire_cli
```bash
dart pub global activate flutterfire_cli
```

### 4.2. Thêm vào PATH (chỉ làm 1 lần)
```bash
# Check xem đã có chưa
echo $PATH | grep .pub-cache

# Nếu chưa có, thêm vào ~/.zshrc (hoặc ~/.bash_profile)
echo 'export PATH="$PATH:$HOME/.pub-cache/bin"' >> ~/.zshrc
source ~/.zshrc
```

### 4.3. Verify installation
```bash
which flutterfire
# Output: /Users/tranduong/.pub-cache/bin/flutterfire
```

**✅ CHECKPOINT 4:** Lệnh `flutterfire` đã chạy được?

---

## BƯỚC 5: CHẠY FLUTTERFIRE CONFIGURE (5 phút)

### 5.1. Login Firebase
```bash
firebase login
# Browser sẽ mở, đăng nhập Google
```

### 5.2. Chạy configure
```bash
cd /Users/tranduong/Downloads/dau-gia-app-main
flutterfire configure --project=<YOUR_PROJECT_ID> --platforms=android,ios
```

**Thay <YOUR_PROJECT_ID> bằng Project ID ở Bước 1.3**

### 5.3. Chọn options
```
? Which platforms should your configuration support?
  ✓ android
  ✓ ios
  
? Which Android application should this configuration apply to?
  → com.hutech.dau_gia_app (android/app)
  
? Which iOS application should this configuration apply to?
  → com.hutech.dauGiaApp (ios/Runner)
```

### 5.4. Files sẽ được tạo
```
✅ lib/firebase_options.dart
✅ android/app/google-services.json
✅ ios/Runner/GoogleService-Info.plist
✅ firebase.json
```

**✅ CHECKPOINT 5:** Các files đã được tạo?

---

## BƯỚC 6: LẤY SHA-1/SHA-256 (3 phút)

### 6.1. Lấy fingerprints (macOS)
```bash
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey \
  -storepass android \
  -keypass android | grep -E "SHA1|SHA256"
```

**Output mẫu:**
```
SHA1: A1:B2:C3:D4:E5:F6:...
SHA256: 11:22:33:44:55:66:...
```

### 6.2. Copy cả 2 dòng SHA1 và SHA256

**✅ CHECKPOINT 6:** Đã có SHA1 và SHA256?

---

## BƯỚC 7: ADD FINGERPRINTS VÀO FIREBASE (3 phút)

### 7.1. Vào Firebase Console
```
1. Project settings (bánh răng)
2. Tab "General"
3. Scroll xuống "Your apps"
4. Chọn app Android (com.hutech.dau_gia_app)
```

### 7.2. Add SHA fingerprints
```
1. Click "Add fingerprint"
2. Paste SHA1
3. Click "Add fingerprint" lại
4. Paste SHA256
5. Click "Save" (nếu có)
```

### 7.3. Download lại google-services.json
```
1. Click "google-services.json" để tải về
2. Replace file cũ:
   mv ~/Downloads/google-services.json \
      /Users/tranduong/Downloads/dau-gia-app-main/android/app/
```

**✅ CHECKPOINT 7:** SHA fingerprints đã được add?

---

## BƯỚC 8: VERIFY FILES (2 phút)

### 8.1. Check files tồn tại
```bash
cd /Users/tranduong/Downloads/dau-gia-app-main

# Check 3 files quan trọng
ls -la lib/firebase_options.dart
ls -la android/app/google-services.json
ls -la ios/Runner/GoogleService-Info.plist
```

### 8.2. Verify content
```bash
# File không được rỗng
wc -l lib/firebase_options.dart
# Output: ~100 lines

wc -l android/app/google-services.json
# Output: ~40 lines

wc -l ios/Runner/GoogleService-Info.plist
# Output: ~40 lines
```

**✅ CHECKPOINT 8:** Cả 3 files đều có nội dung?

---

## BƯỚC 9: TEST APP (5 phút)

### 9.1. Install dependencies
```bash
flutter pub get
```

### 9.2. Run analyze
```bash
flutter analyze
# Không có lỗi về firebase_options
```

### 9.3. Run on iOS Simulator
```bash
# Mở simulator trước
open -a Simulator

# Chạy app
flutter run -d "iPhone 17 Pro Max"
```

### 9.4. Test Firebase connection
```
1. App khởi động → Splash screen
2. Vào màn Login
3. Nếu không crash = Firebase connect OK ✅
```

**✅ CHECKPOINT 9:** App chạy không crash?

---

## BƯỚC 10: SHARE VỚI NHÓM (5 phút)

### 10.1. Tạo folder để share
```bash
mkdir ~/Desktop/firebase-files-for-team
cd ~/Desktop/firebase-files-for-team
```

### 10.2. Copy 3 files quan trọng
```bash
cp /Users/tranduong/Downloads/dau-gia-app-main/lib/firebase_options.dart .
cp /Users/tranduong/Downloads/dau-gia-app-main/android/app/google-services.json .
cp /Users/tranduong/Downloads/dau-gia-app-main/ios/Runner/GoogleService-Info.plist .
```

### 10.3. Tạo file hướng dẫn
```bash
cat > HOW_TO_USE.txt << 'GUIDE'
# HƯỚNG DẪN SỬ DỤNG FIREBASE FILES

## Files trong folder này:
1. firebase_options.dart → Copy vào: lib/firebase_options.dart
2. google-services.json → Copy vào: android/app/google-services.json
3. GoogleService-Info.plist → Copy vào: ios/Runner/GoogleService-Info.plist

## Sau khi copy:
flutter pub get
flutter run

## Số điện thoại test OTP:
Phone: +84900000001
Code: 123456

## Chạy với số test:
flutter run --dart-define=PHONE_TEST_MODE=true

## Lưu ý:
- KHÔNG commit 3 files này lên Git
- Chỉ share trong nhóm chat riêng
- Nếu cần thêm SHA-1 cho máy khác, nhắn Dưỡng

## Firebase Console:
https://console.firebase.google.com
Project: dau-gia-app-hutech
Email: (email của Dưỡng)

## Contact:
Dưỡng - Module BIDDING
GUIDE
```

### 10.4. Zip và gửi
```bash
cd ~/Desktop
zip -r firebase-files-for-team.zip firebase-files-for-team
```

**Gửi file `firebase-files-for-team.zip` vào nhóm chat riêng**

**✅ CHECKPOINT 10:** Đã gửi files cho team?

---

## 🎯 TỔNG KẾT

### ✅ Đã hoàn thành:
- [x] Firebase project created
- [x] Authentication enabled (Email + Phone)
- [x] Firestore database created
- [x] Firestore rules uploaded
- [x] flutterfire CLI installed
- [x] firebase_options.dart generated
- [x] google-services.json generated
- [x] GoogleService-Info.plist generated
- [x] SHA fingerprints added
- [x] App tested successfully
- [x] Files shared with team

### 📂 Files quan trọng:
```
✅ lib/firebase_options.dart
✅ android/app/google-services.json
✅ ios/Runner/GoogleService-Info.plist
```

### 🔑 Thông tin quan trọng:
```
Project ID: (ghi ở đây)
Project Name: dau-gia-app-hutech
Location: asia-southeast1
Test Phone: +84900000001
Test OTP: 123456
```

### 🚀 Ready to use!
Team có thể test ngay với Firebase thật!

---

**Người setup:** Dưỡng  
**Ngày:** $(date +"%Y-%m-%d")  
**Status:** ✅ HOÀN TẤT

