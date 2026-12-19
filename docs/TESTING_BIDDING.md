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

# Generate firebase_options.dart
flutterfire configure
```

### 2. Cần file `google-services.json` (cho Android)

**File này KHÔNG có trên Git**. Nhận từ Khang và copy vào:
- `android/app/google-services.json`

### 3. Thêm SHA-1 fingerprint (để test trên máy thật)

**Lấy SHA-1 của máy:**
```bash
cd android
./gradlew signingReport
```

Gửi SHA-1 cho Khang để add vào Firebase Console.

## Kiểm tra code đã compile

```bash
# Kiểm tra không có lỗi syntax
flutter analyze

# Chạy unit tests (khi có)
flutter test
```

## Test trên Emulator/Máy thật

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

### Test 3: Real-time updates (2 máy)

**Setup:** Cần 2 máy/emulator cùng lúc

**Bước:**
1. **Máy A**: Đăng nhập user A, vào phiên X
2. **Máy B**: Đăng nhập user B, vào phiên X
3. **Máy A**: Đặt giá 100.000 VND
4. **Kiểm tra Máy B:**
   - ✅ Giá hiện tại tự động cập nhật thành 100.000 VND
   - ✅ Lịch sử đặt giá hiện bid của user A
   - ✅ User A được highlight là highest bidder
   - ✅ Giá tối thiểu cập nhật
   - ✅ **KHÔNG có SnackBar** (theo spec đã chọn)
5. **Máy B**: Đặt giá 150.000 VND
6. **Kiểm tra Máy A:**
   - ✅ Giá tự động cập nhật thành 150.000 VND
   - ✅ Lịch sử cập nhật
   - ✅ User B là highest bidder

### Test 4: Transaction conflict (đặt giá cùng lúc)

**Setup:** 2 máy/emulator

**Bước:**
1. Cả 2 máy vào cùng một phiên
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

- [ ] Code compile không lỗi (`flutter analyze`)
- [ ] Đặt giá thành công với quick bid
- [ ] Đặt giá thành công với manual input
- [ ] Validation errors hiển thị đúng
- [ ] Chủ phiên không thể đặt giá
- [ ] Real-time updates hoạt động (test 2 máy)
- [ ] Transaction conflict được handle đúng
- [ ] Countdown timer đếm ngược đúng
- [ ] Auto-close phiên khi hết giờ
- [ ] Bid history hiển thị đúng (highlight, sort, format)
- [ ] Auto-scroll khi có bid mới
- [ ] Error messages hiển thị đúng (tiếng Việt)
- [ ] Loading state hiển thị khi đang đặt giá

## Ghi chú kết quả test

Ghi kết quả vào đây sau khi test:

```
Ngày test: __/__/2026
Người test: Dương

✅ PASS / ❌ FAIL:
- [ ] Test 1: Đặt giá thành công
- [ ] Test 2: Validation errors
- [ ] Test 3: Real-time updates (2 máy)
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

### Lỗi: "Bad state: No element"
- **Nguyên nhân:** Chưa có document auction trong Firestore
- **Fix:** Chạy `tools/seed_auctions.dart` để tạo dữ liệu mẫu

### Lỗi: "FirebaseOptions cannot be null"
- **Nguyên nhân:** Chưa có file `firebase_options.dart`
- **Fix:** Xin file từ Khang hoặc copy từ `.example.dart`

### Lỗi: "Failed to get document because the client is offline"
- **Nguyên nhân:** Mất kết nối hoặc Firestore rules chặn
- **Fix:** Kiểm tra wifi và rules trong Firebase Console

### Countdown không chạy
- **Nguyên nhân:** Timer không được khởi tạo
- **Fix:** Kiểm tra `CountdownTimer` có được add vào widget tree không

### Real-time không cập nhật
- **Nguyên nhân:** Stream không được listen
- **Fix:** Kiểm tra `StreamBuilder` trong UI

## Liên hệ

Nếu gặp vấn đề khi test module BIDDING, liên hệ:
- **Dương** (phụ trách module BIDDING)
- **Khang** (trưởng nhóm - Firebase setup)
