# Nhật ký làm việc hằng ngày

Mỗi người ghi 2–3 dòng mỗi ngày làm việc: **đã làm gì**, **sẽ làm gì**, **vướng gì**.
Thêm vào cuối mục của ngày hôm đó (tạo mục ngày mới nếu chưa có), commit cùng PR buổi tối.
Để tránh xung đột khi merge, mỗi người chỉ sửa dòng của mình.

Mẫu:

```
### Ngày N — dd/mm/yyyy
- **Tên** — Đã làm: ... · Tiếp theo: ... · Vướng: ...
```

---

### Ngày 1 — 16/12/2026
- **Khang** — Đã làm: dựng khung dự án (cấu trúc thư mục, model, interface service, route, rules mẫu), tạo repo. · Tiếp theo: cấu hình Firebase, gửi file cấu hình cho nhóm. · Vướng: —
- **Đạt** —
- **Dương** —
- **Hoàng** —

### Ngày 3 — 18/12/2026 (làm bù phần Auth của ngày 2)
- **Khang** — Đã làm: viết toàn bộ module Auth (đăng ký, xác minh email, đăng nhập + nhớ email, quên mật khẩu, OTP SĐT, AuthProvider, chuyển hướng router, dịch lỗi tiếng Việt, test validator). · Tiếp theo: tạo project Firebase, bật Email/Password + Phone, gửi file cấu hình + SHA-1 cho nhóm, chạy thử trên emulator. · Vướng: chưa chạy thử với Firebase thật.
- **Khang** (chiều) — Đã làm: ô "Ghi nhớ đăng nhập" (shared_preferences) + AuthGate có màn chờ (Splash → Login / Xác minh email / Home); sửa màn chờ xác minh không nhấp nháy nút; gửi email xác minh trước khi ghi hồ sơ, bù hồ sơ `users/{uid}` khi đăng nhập; chế độ demo OTP với số test Firebase (`--dart-define=PHONE_TEST_MODE=true`); thêm mã lỗi tiếng Việt; 15 test mới. · Tiếp theo: tạo project Firebase, chạy thử toàn bộ luồng auth trên emulator, review PR của nhóm. · Vướng: chưa có Firebase thật nên chưa chạy trên máy.


### Ngày 4 — 19/12/2026
- **Đạt** — Đã làm: hoàn thiện `AuctionModel` (trạng thái active/ended/cancelled, `effectiveStatusAt`, `canOwnerModify`, `copyWith`); `FirestoreAuctionService` (stream realtime danh sách/chi tiết/theo người bán, tạo, sửa, hủy bằng transaction); `AuctionFilter` tìm theo tên không dấu + lọc danh mục/trạng thái + 4 kiểu sắp xếp; `ImageHelper` nén ảnh < 300KB; màn Trang chủ (lưới thẻ, chip danh mục, đếm giờ), Tìm kiếm/lọc, Đăng/Sửa sản phẩm (validate), Chi tiết (thông tin tĩnh + chỗ gắn `AuctionBiddingSection` cho Dương); `AuctionCard` dùng chung cho Hoàng; script `tools/seed_auctions.dart` (13 phiên mẫu); 16 test. Sửa `firestore.rules` cho phép chủ phiên sửa giá/giờ kết thúc và hủy (status → cancelled) khi chưa có bid. · Tiếp theo: chạy thử với Firebase thật khi có file cấu hình, seed dữ liệu, ghép widget bidding với Dương. · Vướng: chưa có `firebase_options.dart` thật nên chưa chạy trên máy; repo chưa có nhánh `develop` (mở PR vào `main` hoặc nhờ Khang tạo lại `develop`).


### Ngày 5 — 19/12/2026
- **Dương** — Đã làm: hoàn thiện module Bidding - `FirestoreBidService` (placeBid với transaction + 5 validation rules, watchBids stream realtime limit 50, closeAuctionIfExpired); `BidProvider` (state management với isPlacing, errorMessage, clearError); 3 UI widgets (`BidPanel` với quick bid + manual input + inline error, `BidHistoryList` với realtime updates + auto-scroll + highlight highest bid, `CountdownTimer` với 1-second interval + auto-close). Tất cả có error messages tiếng Việt, khớp với spec đã tạo. 5 commits. · Tiếp theo: test với Firebase thật khi có file cấu hình, ghép với AuctionDetailScreen của Đạt, chạy thử 2 máy đặt giá cùng lúc. · Vướng: chưa có `firebase_options.dart` thật nên chưa chạy trên máy; Flutter SDK version (đã code 3.11.1 nhưng pubspec yêu cầu ^3.14.3).
