# Hướng dẫn Test Module BIDDING

## Yêu cầu trước khi test

### 1. Cần có file `firebase_options.dart`

**File này KHÔNG có trên Git**. Có 2 cách lấy:

**Cách 1: Nhận từ trưởng nhóm (Khang)**
- Khang sẽ gửi file `firebase_options.dart` qua nhóm chat riêng
- Copy file vào: `lib/firebase_options.dart`

**Cách 2: Tự generate (nếu có quyền truy cập Firebase project)**
```bash
# Cài flutterfire CLI
dart pub global activate flutterfire_cli

# Generate firebase_options.dart (support cả Android và iOS)
flutterfire configure
```

### 2. Cần file platform-specific Firebase config

**Android:**
- File: `android/app/google-services.json`
- Nhận từ Khang và copy vào đúng path

**iOS:**
- File: `ios/Runner/GoogleService-Info.plist`
- Nhận từ Khang và copy vào đúng path

### 3. Setup platform-specific (nếu test trên máy thật)

**Android - Thêm SHA-1 fingerprint:**
```bash
cd android
./gradlew signingReport
```
Gửi SHA-1 cho Khang để add vào Firebase Console.

**iOS - Không cần thêm gì** (đã có bundle identifier trong project)

## Kiểm tra code đã compile

```bash
# Kiểm tra không có lỗi syntax
flutter analyze

# Chạy unit tests (khi có)
flutter test
```

## Test trên iOS Simulator

### 1. Mở Simulator
```bash
# List các simulator có sẵn
xcrun simctl list devices

# Hoặc mở iOS Simulator trực tiếp
open -a Simulator
```

### 2. Chạy app
```bash
# Chạy trên simulator đang mở
flutter run

# Hoặc chọn simulator cụ thể
flutter run -d "iPhone 15 Pro"
```

## Test trên iOS Device (iPhone thật)

### 1. Kết nối iPhone qua USB

### 2. Trust development certificate
- Mở iPhone: **Settings → General → VPN & Device Management**
- Trust certificate từ Apple ID của bạn

### 3. Chạy app
```bash
flutter run
```

## Test trên Android Emulator/Device

### 1. Start emulator
```bash
flutter emulators
flutter emulators --launch <tên-máy-ảo>
```

### 2. Chạy app
```bash
flutter run
```

## Kịch bản test module BIDDING

### Test 1: Đặt giá thành công

**Bước:**
1. Đăng nhập với user A
2. Vào màn hình chi tiết phiên đấu giá (đang active)
3. Kiểm tra hiển thị:
   - ✅ Giá hiện tại
   - ✅ Giá đặt tối thiểu
   - ✅ Nút đặt nhanh (+bước giá)
   - ✅ Input nhập giá tùy chỉnh
   - ✅ Đồng hồ đếm ngược
4. Nhấn nút "Đặt nhanh"
5. **Mong đợi:**
   - Loading indicator hiện
   - Giá được cập nhật
   - Lịch sử đặt giá hiện bid mới (ở đầu)
   - Highest bid được highlight (màu vàng)
   - Input được clear (nếu dùng manual input)

### Test 2: Validation errors

**Test 2.1: Giá quá thấp**
1. Nhập giá < currentPrice + bidIncrement
2. Nhấn "Đặt giá"
3. **Mong đợi:** Error message inline "Giá đặt tối thiểu: XXX VND"

**Test 2.2: Chủ phiên không thể đặt giá**
1. Đăng nhập với user đã tạo phiên đấu giá
2. Vào chi tiết phiên của chính mình
3. **Mong đợi:** 
   - Nút đặt giá bị disable
   - Hiện message "Chủ phiên không thể đặt giá"

**Test 2.3: Phiên đã kết thúc**
1. Vào phiên có status = 'ended' hoặc đã qua endTime
2. **Mong đợi:**
   - Nút đặt giá bị disable
   - Hiện message "Phiên đấu giá đã kết thúc"

### Test 3: Real-time updates (2 thiết bị)

**Setup:** Cần 2 thiết bị cùng lúc (có thể là: iPhone + Android, 2 Simulators, Simulator + Device)

**Bước:**
1. **Thiết bị A**: Đăng nhập user A, vào phiên X
2. **Thiết bị B**: Đăng nhập user B, vào phiên X
3. **Thiết bị A**: Đặt giá 100.000 VND
4. **Kiểm tra Thiết bị B:**
   - ✅ Giá hiện tại tự động cập nhật thành 100.000 VND
   - ✅ Lịch sử đặt giá hiện bid của user A
   - ✅ User A được highlight là highest bidder
   - ✅ Giá tối thiểu cập nhật
   - ✅ **KHÔNG có SnackBar** (theo spec đã chọn)
5. **Thiết bị B**: Đặt giá 150.000 VND
6. **Kiểm tra Thiết bị A:**
   - ✅ Giá tự động cập nhật thành 150.000 VND
   - ✅ Lịch sử cập nhật
   - ✅ User B là highest bidder

**Test cross-platform:** Thử 1 iOS + 1 Android để kiểm tra real-time hoạt động cross-platform

### Test 4: Transaction conflict (đặt giá cùng lúc)

**Setup:** 2 thiết bị

**Bước:**
1. Cả 2 thiết bị vào cùng một phiên
2. **Đồng thời**: Cả 2 nhấn "Đặt giá" cùng lúc (trong vòng 1 giây)
3. **Mong đợi:**
   - Một người thành công
   - Người kia nhận error: "Có người vừa đặt giá. Vui lòng thử lại"
   - Giá chỉ tăng một lần (không double-increment)

### Test 5: Countdown timer

**Bước:**
1. Vào phiên đấu giá còn < 2 phút
2. **Kiểm tra:**
   - ✅ Đồng hồ đếm ngược từng giây (mm:ss)
   - ✅ Khi hết giờ: hiện "Đã kết thúc"
   - ✅ Màu đổi từ cam -> đỏ khi hết giờ
3. **Kiểm tra auto-close:**
   - Khi timer về 00:00, phiên tự động đóng (status -> ended)
   - Nút đặt giá bị disable
   - Nếu có người thắng, hiển thị winnerId

### Test 6: Bid history

**Kiểm tra:**
- ✅ Danh sách hiện đúng 50 bid gần nhất (nếu có nhiều hơn)
- ✅ Sắp xếp mới nhất lên đầu
- ✅ Highest bid (đầu tiên) có badge "Cao nhất" màu cam
- ✅ Bid của mình có màu nền khác (xanh nhạt)
- ✅ Hiện đúng: tên người đặt, số tiền (format VND), thời gian tương đối
- ✅ Auto-scroll lên đầu khi có bid mới

### Test 7: Error handling

**Test 7.1: Mất mạng**
1. Tắt wifi/data
2. Nhấn "Đặt giá"
3. **Mong đợi:** "Không có kết nối mạng. Vui lòng kiểm tra và thử lại"

**Test 7.2: Chưa đăng nhập**
1. Đăng xuất
2. Vào chi tiết phiên
3. **Mong đợi:** 
   - Nút đặt giá disable
   - Message "Vui lòng đăng nhập để đặt giá"

## Checklist hoàn thành

**Compilation:**
- [ ] Code compile không lỗi (`flutter analyze`)

**Functionality:**
- [ ] Đặt giá thành công với quick bid
- [ ] Đặt giá thành công với manual input
- [ ] Validation errors hiển thị đúng
- [ ] Chủ phiên không thể đặt giá

**Real-time:**
- [ ] Real-time updates hoạt động (test 2 thiết bị)
- [ ] Transaction conflict được handle đúng
- [ ] Cross-platform real-time (iOS ↔ Android)

**Timer & Auto-close:**
- [ ] Countdown timer đếm ngược đúng
- [ ] Auto-close phiên khi hết giờ

**UI:**
- [ ] Bid history hiển thị đúng (highlight, sort, format)
- [ ] Auto-scroll khi có bid mới
- [ ] Error messages hiển thị đúng (tiếng Việt)
- [ ] Loading state hiển thị khi đang đặt giá

**Platform-specific:**
- [ ] Test trên iOS Simulator
- [ ] Test trên iOS Device (iPhone thật)
- [ ] Test trên Android Emulator
- [ ] Test trên Android Device

## Ghi chú kết quả test

Ghi kết quả vào đây sau khi test:

```
Ngày test: __/__/2026
Người test: Dưỡng
Platform: iOS / Android

✅ PASS / ❌ FAIL:
- [ ] Test 1: Đặt giá thành công
- [ ] Test 2: Validation errors
- [ ] Test 3: Real-time updates (2 thiết bị)
- [ ] Test 4: Transaction conflict
- [ ] Test 5: Countdown timer
- [ ] Test 6: Bid history
- [ ] Test 7: Error handling

Bugs phát hiện:
(ghi ở đây nếu có)

Screenshot/Video:
(đính kèm nếu có)
```

## Troubleshooting

### iOS-specific issues

**Lỗi: "No valid code signing certificates were found"**
- **Nguyên nhân:** Chưa có Apple Developer certificate
- **Fix (cho development):** Xcode sẽ tự tạo certificate khi lần đầu build
  ```bash
  open ios/Runner.xcworkspace
  # Trong Xcode: Signing & Capabilities → chọn Team
  ```

**Lỗi: "Could not find GoogleService-Info.plist"**
- **Nguyên nhân:** Thiếu file Firebase config cho iOS
- **Fix:** Copy file từ Khang vào `ios/Runner/GoogleService-Info.plist`

**Lỗi: "Failed to launch com.hutech.dau_gia_app"**
- **Nguyên nhân:** Chưa trust developer certificate trên iPhone
- **Fix:** Settings → General → VPN & Device Management → Trust

### Android-specific issues

**Lỗi: "Bad state: No element"**
- **Nguyên nhân:** Chưa có document auction trong Firestore
- **Fix:** Chạy `tools/seed_auctions.dart` để tạo dữ liệu mẫu

**Lỗi: "FirebaseOptions cannot be null"**
- **Nguyên nhân:** Chưa có file `firebase_options.dart`
- **Fix:** Xin file từ Khang hoặc copy từ `.example.dart`

**Lỗi: "Failed to get document because the client is offline"**
- **Nguyên nhân:** Mất kết nối hoặc Firestore rules chặn
- **Fix:** Kiểm tra wifi và rules trong Firebase Console

### Common issues

**Countdown không chạy**
- **Nguyên nhân:** Timer không được khởi tạo
- **Fix:** Kiểm tra `CountdownTimer` có được add vào widget tree không

**Real-time không cập nhật**
- **Nguyên nhân:** Stream không được listen
- **Fix:** Kiểm tra `StreamBuilder` trong UI

**Performance issues trên iOS**
- **Nguyên nhân:** Debug mode chậm hơn release
- **Fix:** Build release mode: `flutter run --release`

## Các lệnh hữu ích

```bash
# Kiểm tra Firebase setup
./check_firebase.sh

# List iOS simulators
xcrun simctl list devices

# List Android emulators
flutter emulators

# Chạy trên device cụ thể
flutter devices
flutter run -d <device-id>

# Build release (nhanh hơn debug)
flutter run --release

# Clean build (nếu có vấn đề)
flutter clean && flutter pub get
```

## Liên hệ

Nếu gặp vấn đề khi test module BIDDING, liên hệ:
- **Dưỡng** (phụ trách module BIDDING)
- **Khang** (trưởng nhóm - Firebase setup)
