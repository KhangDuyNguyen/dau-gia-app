# 🔄 Đồng bộ dữ liệu giữa iOS và Android

## ✅ Tin tốt: Firebase tự động đồng bộ!

**Firebase Firestore tự động real-time sync giữa tất cả platforms:**
- Android ↔ iOS
- iOS ↔ Android
- Android ↔ Android
- iOS ↔ iOS

**Không cần code thêm gì!** Module BIDDING đã được implement với Firestore streams nên tự động sync.

---

## 🎯 Yêu cầu để iOS và Android dùng chung data

### 1. Cả 2 platforms phải kết nối cùng Firebase Project

**Kiểm tra `projectId` phải giống nhau:**

**Android:** Mở `android/app/google-services.json`
```json
{
  "project_info": {
    "project_id": "your-project-id"  // ← Ghi nhớ ID này
  }
}
```

**iOS:** Mở `ios/Runner/GoogleService-Info.plist`
```xml
<key>PROJECT_ID</key>
<string>your-project-id</string>  <!-- ← Phải giống Android -->
```

**Dart:** Mở `lib/firebase_options.dart`
```dart
static const FirebaseOptions android = FirebaseOptions(
  projectId: 'your-project-id',  // ← Android
  ...
);

static const FirebaseOptions ios = FirebaseOptions(
  projectId: 'your-project-id',  // ← iOS - Phải giống Android
  ...
);
```

✅ **Nếu `projectId` giống nhau → Data sẽ đồng bộ!**

---

## 🧪 Test đồng bộ iOS ↔ Android

### Setup: 2 thiết bị (1 iOS + 1 Android)

**Cách 1: iOS Simulator + Android Emulator**
```bash
# Terminal 1: Start iOS Simulator
open -a Simulator
cd /path/to/project
flutter run -d "iPhone 15 Pro"

# Terminal 2: Start Android Emulator
flutter emulators --launch <android-emulator>
cd /path/to/project
flutter run -d <android-emulator-id>
```

**Cách 2: iPhone thật + Android thật**
```bash
# Kết nối cả 2 device qua USB
flutter devices

# Chạy trên iPhone
flutter run -d <iphone-id>

# Chạy trên Android
flutter run -d <android-id>
```

### Test real-time bidding cross-platform:

**Bước 1: Đăng nhập 2 user khác nhau**
- **iOS**: Đăng nhập user A
- **Android**: Đăng nhập user B

**Bước 2: Cả 2 vào cùng phiên đấu giá**

**Bước 3: iOS đặt giá**
1. iOS (user A): Nhấn "Đặt nhanh" → 100.000 VND
2. **Kiểm tra Android:**
   - ✅ Giá cập nhật ngay thành 100.000 VND
   - ✅ Lịch sử bid hiện user A
   - ✅ User A được highlight

**Bước 4: Android đặt giá**
1. Android (user B): Nhấn "Đặt nhanh" → 150.000 VND
2. **Kiểm tra iOS:**
   - ✅ Giá cập nhật ngay thành 150.000 VND
   - ✅ Lịch sử bid hiện user B
   - ✅ User B được highlight

**Mong đợi:** Cả 2 màn hình cập nhật trong vòng 1-2 giây!

---

## 🔍 Troubleshooting: Data không đồng bộ

### Vấn đề 1: iOS và Android thấy data khác nhau

**Nguyên nhân:** Đang kết nối 2 Firebase projects khác nhau

**Cách fix:**
1. Kiểm tra `projectId` trong 3 files config (phải giống nhau)
2. Xin lại file config từ Khang (đảm bảo cùng project)
3. Chạy `flutterfire configure` lại (nếu có quyền)

### Vấn đề 2: Data sync chậm (> 5 giây)

**Nguyên nhân:** Mạng chậm hoặc Firestore offline mode

**Cách fix:**
1. Kiểm tra kết nối mạng
2. Verify Firestore persistence settings:
   ```dart
   // Không nên enable offline persistence cho realtime bidding
   FirebaseFirestore.instance.settings = const Settings(
     persistenceEnabled: false,  // ← Tắt offline cache
   );
   ```

### Vấn đề 3: iOS thấy data nhưng Android không

**Nguyên nhân:** Firestore Security Rules chặn Android

**Cách fix:**
1. Mở Firebase Console → Firestore → Rules
2. Kiểm tra rules cho phép cả 2 platforms:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       // Rules cho auctions
       match /auctions/{auctionId} {
         allow read: if true;  // Cho phép đọc từ mọi platform
         
         // Rules cho bids subcollection
         match /bids/{bidId} {
           allow read: if true;
           allow create: if request.auth != null;  // Cần đăng nhập
         }
       }
     }
   }
   ```

### Vấn đề 4: Countdown timer không sync

**Lưu ý:** Countdown timer **KHÔNG sync** giữa devices!

**Giải thích:** 
- Mỗi device có timer riêng đếm từ `endTime`
- Thời gian có thể lệch 1-2 giây do:
  - Giờ thiết bị không chính xác
  - Network latency

**Không phải bug!** Timer chỉ để hiển thị, phần quan trọng là `endTime` trong Firestore (đã sync).

---

## 📊 Kiểm tra data trong Firebase Console

### Cách xem data realtime:

1. Mở Firebase Console: https://console.firebase.google.com
2. Chọn project của bạn
3. Vào **Firestore Database**
4. Tìm collection `auctions`
5. Click vào auction ID để xem chi tiết
6. Expand subcollection `bids`

**Khi iOS hoặc Android đặt giá, bạn sẽ thấy:**
- Document mới trong `bids/` subcollection
- Field `currentPrice` trong auction document cập nhật
- Field `highestBidderId` và `bidCount` thay đổi

**Tất cả thay đổi này tự động sync đến mọi device đang listen!**

---

## ✨ Cách hoạt động của real-time sync

### Architecture:

```
iOS Device                Firebase Cloud              Android Device
    │                          │                           │
    ├─ Listen stream ─────────→│                           │
    │                          │←───── Listen stream ──────┤
    │                          │                           │
    │                          │                           │
    ├─ Place bid ─────────────→│                           │
    │                     [Update DB]                      │
    │                          │                           │
    │←──── New bid ────────────┤                           │
    │                          ├────── New bid ───────────→│
    │                          │                           │
   UI updates               Firestore                  UI updates
  automatically            (single source              automatically
                            of truth)
```

### Code trong module BIDDING:

**BidService.watchBids():**
```dart
Stream<List<BidModel>> watchBids(String auctionId, {int limit = 50}) {
  return _db
      .collection('auctions')
      .doc(auctionId)
      .collection('bids')
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()  // ← Tự động listen changes từ Firestore
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return BidModel.fromMap(doc.data(), doc.id);
    }).toList();
  });
}
```

**Widget listen stream:**
```dart
StreamBuilder<List<BidModel>>(
  stream: provider.watchBids(auctionId),  // ← Nhận updates tự động
  builder: (context, snapshot) {
    final bids = snapshot.data ?? [];
    // UI tự động rebuild khi có bid mới
    return ListView.builder(...);
  },
)
```

**Khi iOS đặt giá:**
1. iOS gọi `placeBid()` → Ghi vào Firestore
2. Firestore broadcast change đến tất cả listeners
3. Android nhận snapshot update → UI rebuild tự động
4. iOS cũng nhận snapshot update → UI rebuild

**Không cần socket, polling, hay sync manual!** Firebase Firestore handle tất cả.

---

## 🎓 Summary

✅ **iOS và Android tự động sync** nếu:
- Cùng Firebase project (`projectId` giống nhau)
- Có file config đúng (google-services.json + GoogleService-Info.plist)
- Code sử dụng Firestore `.snapshots()` (đã có trong BidService)

✅ **Real-time bidding hoạt động cross-platform**:
- iOS user đặt giá → Android user thấy ngay
- Android user đặt giá → iOS user thấy ngay
- Latency: 1-2 giây (phụ thuộc network)

✅ **Không cần code thêm**: Module BIDDING đã implement đúng!

❌ **Countdown timer KHÔNG sync** (không cần thiết - mỗi device đếm riêng từ `endTime`)

---

## 📞 Liên hệ

Nếu iOS và Android không sync data:
1. Chạy `./check_firebase.sh` để verify config
2. Kiểm tra `projectId` trong 3 files config
3. Liên hệ Khang để verify Firebase project setup
4. Kiểm tra Firestore rules trong Firebase Console
