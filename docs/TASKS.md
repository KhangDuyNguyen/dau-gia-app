# Phân công công việc (14 ngày)

> Ghi chú: bản này được soạn theo nhánh/module đã thống nhất (khang-auth, dat-auction,
> bidding-module-duong, hoang-profile). Nếu nhóm có bản "Phần B" chi tiết hơn thì cập nhật lại file này.

Đánh dấu `[x]` khi xong và đã merge vào `develop`. Mỗi việc nên là 1 hoặc vài commit nhỏ.

## Mốc chung

| Ngày | Mốc |
|---|---|
| 1 | Khung dự án, Firebase, repo GitHub, mọi người clone và chạy được app |
| 2–9 | Làm chức năng theo module, PR vào `develop` mỗi tối |
| 10 | Đóng băng tính năng: ghép luồng đầy đủ đăng nhập → đăng bán → đặt giá → kết thúc |
| 11–12 | Thử nhiều máy cùng lúc (2 máy ảo / máy ảo + điện thoại), sửa lỗi |
| 13 | Merge `develop` → `main`, quay video demo, viết báo cáo |
| 14 | Dự phòng, kiểm tra lại README (bảng trạng thái), nộp bài |

## Khang — `feature/khang-auth` (trưởng nhóm)

- [ ] Tạo project Firebase, bật Auth (Email/Password, Phone), Firestore, publish rules — _Dương đã tạo project `dau-gia-app-23d60`, bật Email/Password và Firestore; còn bật Phone + số thử, cho phép SMS tới Việt Nam, đăng lại rules mới (đổi thêm ngày 26/12), tạo index `bids.bidderId`. Khang đã làm đủ các bước này trên project riêng `dau-gia-app-hutech` để chạy thử (02/01)_
- [ ] Gửi `firebase_options.dart` + `google-services.json` cho nhóm, thêm SHA-1 của từng người
- [x] `FirebaseAuthService`: registerWithEmail (tạo `users/{uid}` ngay trong FirebaseAuthService, bù lại khi đăng nhập nếu thiếu), sendEmailVerification — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] Màn hình Đăng ký + validate form — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] Màn hình Xác minh email (kiểm tra lại, gửi lại) — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] Màn hình Đăng nhập email, chặn tài khoản chưa xác minh, nhớ email + ô "Ghi nhớ đăng nhập" (shared_preferences) — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] OTP: PhoneLoginScreen (gửi mã) + OtpVerifyScreen (nhập mã, gửi lại sau 60s) — _đã code (18/12), chạy với Firebase thật bằng số thử nghiệm (02/01); chưa thử SMS thật_
- [x] Chế độ demo OTP với số điện thoại test của Firebase (`--dart-define=PHONE_TEST_MODE=true`) — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] Quên mật khẩu — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] Đăng xuất; `AuthProvider` + AuthGate (`features/auth/auth_gate.dart`: Splash → Login / Xác minh email / Home) — _đã code (18/12), chạy với Firebase thật (02/01)_
- [x] Dịch lỗi FirebaseAuthException sang tiếng Việt (`AuthFailure`) — _đã code (18/12), đã thử 5 lỗi thường gặp với trình giả lập Firebase (01/01), 2 lỗi OTP với Firebase thật (02/01)_
- [x] Ghép module của Hoàng và Dương, sửa lỗi khi ghép, test luồng 3 máy (`test/auction_flow_test.dart`) — _22/12_
- [x] Test tự động cho auth: `FirebaseAuthService` và các màn hình qua router thật; sửa 4 lỗi tìm được — _23/12_
- [x] Ghép luồng đầy đủ đăng nhập → đăng bán → đặt giá → kết thúc: `test/auction_flow_test.dart` chạy cả app trên 3 máy; sửa 2 lỗi tìm được — _25/12_
- [x] Thử nhiều máy cùng lúc bằng trình giả lập Firebase, kiểm tra và siết `firestore.rules` (`tools/test_rules.mjs`); sửa 5 lỗi tìm được — _26/12_
- [x] Chạy đủ 5 chức năng auth trên app với trình giả lập Firebase (43 bước, mục 2.4 của `docs/BAO_CAO_NHAP.md`); sửa lỗi chữ báo lỗi không mất khi nhập lại đúng — _01/01_
- [x] Chạy 5 chức năng auth với Firebase thật trên máy ảo Android 16 (mục 2.4 của `docs/BAO_CAO_NHAP.md`) — _02/01_
- [x] Báo cáo phần auth (2.2.1–2.2.5) — _đã viết (23/12), đủ 10 ảnh (02/01)_
- [ ] Hằng ngày: review & merge PR vào `develop`

## Đạt — `feature/dat-auction`

- [ ] `FirestoreAuctionService`: createAuction, watchAuctions, watchAuction, watchAuctionsBySeller, update/cancel/delete — _đã code (19/12), thêm nút Xóa phiên + test tự động (23/12), chờ chạy thử với Firebase thật_
- [ ] `ImageHelper.pickAndCompressToBase64` (image_picker + flutter_image_compress, < 300KB) — _đã code (19/12)_
- [ ] Màn hình Đăng sản phẩm: form + chọn ảnh/URL + chọn thời gian kết thúc; sửa/hủy phiên khi chưa có bid — _đã code (19/12)_
- [ ] Màn hình Danh sách (StreamBuilder, card sản phẩm, chip danh mục) — _đã code (19/12)_
- [ ] Màn hình Tìm kiếm/lọc/sắp xếp (`AuctionFilter`) — _đã code (19/12), thêm lọc theo khoảng giá (23/12)_
- [ ] Màn hình Chi tiết: thông tin sản phẩm realtime, ghép các widget bidding của Dương (`AuctionBiddingSection`) — _đã ghép bidding (22/12), chờ chạy thử với Firebase thật_
- [ ] Widget card sản phẩm dùng chung (`features/auction/widgets/auction_card.dart`: `AuctionCard`, `AuctionGrid`) — _đã code (19/12)_
- [ ] Script dữ liệu mẫu `tools/seed_auctions.dart` — _đã code (19/12), chờ chạy với Firebase thật_

## Dương — `feature/bidding-module-duong`

- [ ] `FirestoreBidService.placeBid` bằng **transaction** (kiểm tra giá, giờ, chủ phiên) — _đã code (19/12), chờ chạy thử với Firebase thật_
- [ ] `watchBids` realtime, widget `BidHistoryList` — _đã code (19/12), sửa khi ghép (22/12)_
- [ ] `BidPanel`: gợi ý giá tối thiểu, nút +bước giá, báo lỗi/thành công — _đã code (19/12), sửa khi ghép (22/12); còn thiếu thông báo đặt giá thành công_
- [ ] `CountdownTimer` đếm từng giây, tự đóng phiên khi hết giờ — _đã code (19/12), sửa khi ghép (22/12)_
- [ ] `closeAuctionIfExpired` bằng transaction; hiển thị người thắng khi phiên kết thúc — _đã code (22/12), chờ chạy thử với Firebase thật_
- [ ] `BidProvider` (trạng thái đang gửi, lỗi) — _đã code (19/12)_
- [ ] Kịch bản thử 2 máy đặt giá cùng lúc, ghi kết quả vào báo cáo — _đã thử bằng trình giả lập Firebase với rules thật (26/12, mục 2.3 của `docs/BAO_CAO_NHAP.md`); còn phải thử trên 2 máy với Firebase thật_

## Hoàng — `feature/hoang-profile`

- [ ] `FirestoreUserService`: getUser, watchUser, createOrUpdateUser, updateUser — _đã code (19/12), có test tự động (29/12), chờ chạy thử với Firebase thật_
- [ ] Màn hình Hồ sơ (ảnh, tên, email, SĐT) realtime — _đã chạy thử trên máy ảo với dữ liệu mẫu (26/12), chờ Firebase thật_
- [ ] Màn hình Sửa hồ sơ + đổi ảnh đại diện (dùng `ImageHelper`) — _đã chạy thử trên máy ảo với dữ liệu mẫu (26/12), chờ Firebase thật_
- [ ] Màn hình Đổi mật khẩu (xác thực lại bằng mật khẩu cũ) — _đã code (19/12), có test tự động (29/12), chờ chạy thử với Firebase thật_
- [x] `SqfliteLocalDbService`: bảng `favorites`, `recent_views` (CRUD đầy đủ, có test) — _đã chạy thử trên máy ảo (26/12)_
- [x] Màn hình Yêu thích + Đã xem gần đây, nút tim trên `AuctionCard` và màn chi tiết — _đã chạy thử trên máy ảo (26/12)_
- [ ] Màn hình Phiên đấu giá của tôi — _đã chạy thử trên máy ảo với dữ liệu mẫu (26/12), chờ Firebase thật_
- [ ] Màn hình Lịch sử đặt giá của tôi (collection group `bids`, cần index) — _đã chạy thử trên máy ảo với dữ liệu mẫu (26/12), có test tự động cho phần đọc dữ liệu (29/12), chờ Firebase thật_
- [ ] Màn hình Cài đặt (sáng/tối, đăng xuất) — _đã chạy thử trên máy ảo với dữ liệu mẫu (26/12), chờ Firebase thật_

## Việc chung cuối kỳ

- [ ] Cập nhật bảng chức năng trong README (Hoàn thành / Chưa hoàn thiện) — trung thực
- [ ] Video demo: đăng ký + xác minh email, OTP, đăng bán, 2 máy đặt giá realtime, kết thúc phiên, hồ sơ. Trước khi quay, bật giờ tự động trên mọi máy: máy sai giờ sẽ đếm ngược sai và có thể không đăng bán được
- [ ] Báo cáo: kiến trúc, cấu trúc Firestore, rules, transaction, ảnh chụp màn hình, phân công
