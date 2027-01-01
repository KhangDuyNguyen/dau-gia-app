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
- **Dương** — Đã làm: hoàn thiện module Bidding - `FirestoreBidService` (placeBid với transaction + 5 validation rules, watchBids stream realtime limit 50, closeAuctionIfExpired); `BidProvider` (state management với isPlacing, errorMessage, clearError); 3 UI widgets (`BidPanel` với quick bid + manual input + inline error, `BidHistoryList` với realtime updates + auto-scroll + highlight highest bid, `CountdownTimer` với 1-second interval + auto-close). Tất cả có error messages tiếng Việt, khớp với spec đã tạo. 5 commits. · Tiếp theo: test với Firebase thật khi có file cấu hình, ghép với AuctionDetailScreen của Đạt, chạy thử 2 máy đặt giá cùng lúc. · Vướng: chưa có `firebase_options.dart` thật nên chưa chạy trên máy; Flutter SDK version (đã code 3.11.1 nhưng pubspec yêu cầu ^3.14.3).
- **Hoàng** — Đã làm: phần 1 module profile: `FirestoreUserService` (đọc/theo dõi/ghi `users/{uid}`), màn Hồ sơ realtime, màn Sửa hồ sơ (tên, SĐT, địa chỉ, ảnh đại diện nén < 100KB lưu base64 hoặc nhập URL), màn Đổi mật khẩu (xác thực lại bằng mật khẩu cũ, dịch lỗi tiếng Việt), test validator. · Tiếp theo: Phiên đấu giá của tôi, Lịch sử đặt giá, Yêu thích/Xem gần đây (sqflite), Cài đặt; chạy thử trên máy ảo khi có file Firebase. · Vướng: chưa có `firebase_options.dart`/`google-services.json` thật nên chưa chạy với Firebase; repo cần Flutter ≥ 3.47 (máy đang nâng cấp từ 3.44).

### Ngày 7 — 22/12/2026
- **Khang** — Đã làm: tạo lại nhánh `develop`; ghép module hồ sơ (Hoàng) và đặt giá (Dương), sửa lỗi lộ ra khi ghép: màn chi tiết vỡ khi có người đặt giá, tên người đặt giá luôn là "Người dùng", tài khoản OTP lộ số điện thoại, chữ không đọc được ở giao diện tối, phiên không tự đóng khi đồng hồ máy chạy nhanh; hiện người thắng ở màn chi tiết; 17 test mới, có test luồng 3 máy với Firestore giả. · Tiếp theo: lấy file cấu hình Firebase từ Dương, bật Phone + số thử, đăng rules mới, chạy thử trên máy ảo. · Vướng: chưa có file Firebase thật, máy chưa cài Android SDK.
- **Hoàng** — Đã làm: phần 2–5 module profile: Phiên đấu giá của tôi (lọc trạng thái, người thắng), Lịch sử đặt giá của tôi (collection group `bids` theo `bidderId`, trạng thái dẫn đầu/bị vượt/thắng/thua; thêm rule `{path=**}/bids`, `firestore.indexes.json`, hướng dẫn tạo index), sqflite `favorites` + `recent_views` có CRUD và giới hạn 50 phiên xem gần đây, `FavoritesProvider`, nút tim trên `AuctionCard` và màn chi tiết (ghi "xem gần đây" khi mở chi tiết), màn Cài đặt sáng/tối + đăng xuất; 10 test mới (sqflite chạy bằng `sqflite_common_ffi`); cập nhật README, bản nháp báo cáo `docs/BAO_CAO_NHAP.md`. · Tiếp theo: chạy thử trên máy ảo, chụp ảnh vào `docs/screenshots/`, mở PR vào `main`. · Vướng: chưa có `firebase_options.dart`/`google-services.json` thật nên chưa đăng nhập được để chụp ảnh; lịch sử đặt giá cần module bidding của Dương được merge.

### Ngày 8 — 23/12/2026
- **Khang** — Đã làm: viết 31 test cho module auth (`FirebaseAuthService` với FirebaseAuth giả, 6 màn hình đi qua router thật) và sửa 4 lỗi test tìm ra: lỗi ở màn Đăng ký/OTP bám theo khi bấm Quay lại, màn Quên mật khẩu vừa báo đã gửi vừa báo lỗi, email chưa đăng ký bị báo "mật khẩu không đúng", tài khoản không có hồ sơ nếu lúc đăng ký gửi email bị lỗi; viết phần auth (2.2.1–2.2.5) trong `docs/BAO_CAO_NHAP.md` và danh sách ảnh cần chụp; chạy thử PR #8 của Hoàng (88 test qua). · Tiếp theo: lấy file cấu hình Firebase từ nhóm, bật Phone + số thử, đăng rules mới, tạo index `bids.bidderId`, chạy trên máy ảo và chụp ảnh. · Vướng: máy chưa có file Firebase và Android SDK nên chưa chạy với Firebase thật.
- **Đạt** — Đã làm: thêm xóa phiên ở màn chi tiết (chỉ chủ phiên, chỉ khi chưa có ai đặt giá, có hộp thoại xác nhận; kiểm tra lại trong transaction); thêm lọc theo khoảng giá ở màn Tìm kiếm; test tự động cho `FirestoreAuctionService`, menu chủ phiên, lọc giá và form đăng sản phẩm (Firestore giả); viết phần auction (2.2.6–2.2.9) trong `docs/BAO_CAO_NHAP.md` và danh sách ảnh cần chụp. · Tiếp theo: chạy `tools/seed_auctions.dart`, thử trên máy ảo, chụp ảnh. · Vướng: vừa có `google-services.json`, chưa thử xong với Firebase thật; máy đang có Dart 3.14.0, dự án cần ≥ 3.14.3 nên phải `flutter upgrade`.
- **Hoàng** — Đã làm: chạy thử Phiên đấu giá của tôi và Lịch sử đặt giá của tôi trên máy ảo bằng dữ liệu mẫu (chưa phải Firebase thật); sửa lỗi Lịch sử đặt giá hiện sai tên phiên khi danh sách đổi thứ tự, thêm 1 test. · Tiếp theo: chạy thử với Firebase thật, chụp ảnh màn hình cho báo cáo. · Vướng: chưa nhận được `google-services.json`; Lịch sử đặt giá cần đăng rules mới và tạo index `bids.bidderId`.

### Ngày 10 — 25/12/2026
- **Khang** — Đã làm: ghép luồng đầy đủ: test 3 máy giờ chạy cả app từ đăng ký/đăng nhập, đăng bán, đặt giá tới lúc có người thắng; sửa 2 lỗi tìm ra: bấm đúp nút Đăng sản phẩm tạo hai phiên, thẻ sản phẩm bị tràn mất dòng đếm giờ trên máy nhỏ hoặc để chữ to. · Tiếp theo: merge PR #8, #9, lấy file cấu hình Firebase, chạy thử nhiều máy với Firebase thật. · Vướng: máy chưa có file Firebase và Android SDK.

### Ngày 11 — 26/12/2026
- **Khang** — Đã làm: thử nhiều máy cùng lúc bằng trình giả lập Firebase (chạy đúng `firestore.rules`, app mở trên trình duyệt): 5 người đặt cùng một giá thì chỉ một người được, người trả cao nhất luôn thắng, không lượt nào lọt sau giờ kết thúc (bảng kết quả ở mục 2.3 của `docs/BAO_CAO_NHAP.md`). Siết `firestore.rules`: chỉ chính chủ đọc được email/SĐT, bước giá phải là số dương, giá mới phải cao hơn đủ một bước, giờ đặt lấy theo server, chủ phiên không tạo được lượt đặt ảo; thêm 32 kiểm tra rules (`tools/test_rules.mjs`). Sửa 5 lỗi app: máy chạy chậm giờ đăng bán bị báo sai lý do, lời nhắc "chưa xác minh email" theo vào Trang chủ, phiên đã kết thúc vẫn nhắc đặt giá cao hơn, phiên đã xóa hiện "Đang tải..." mãi trong lịch sử, nhiều máy cùng nhận là mình đã đóng phiên. · Tiếp theo: Dương đăng lại `firestore.rules`; thử lại trên điện thoại/máy ảo với Firebase thật. · Vướng: máy chưa có file Firebase và Android SDK.
- **Hoàng** — Đã làm: chạy thử module hồ sơ trên máy ảo với dữ liệu mẫu (chưa phải Firebase thật): sửa hồ sơ + đổi ảnh, yêu thích (tắt app mở lại vẫn còn, xóa và hoàn tác được), xem gần đây, phiên của tôi, lịch sử đặt giá, sáng/tối; sửa 2 lỗi nhỏ: nhập lại đúng mà chữ báo lỗi đỏ không mất, phiên đã hủy lại ghi "Kết thúc lúc"; thêm 2 test; chụp 12 ảnh tạm cho báo cáo. · Tiếp theo: thử hồ sơ, đổi mật khẩu, lịch sử đặt giá với Firebase thật rồi chụp lại ảnh. · Vướng: máy chưa có `google-services.json` thật.

### Ngày 14 — 29/12/2026
- **Hoàng** — Đã làm: viết 11 test cho những phần của module hồ sơ chưa có test: đổi mật khẩu (sai mật khẩu cũ, tài khoản OTP), đọc/ghi hồ sơ realtime, đọc lịch sử đặt giá (Firebase giả, chưa phải Firebase thật); thêm ảnh màn Đổi mật khẩu; cập nhật bảng trạng thái trong README và báo cáo nháp. · Tiếp theo: thử hồ sơ, đổi mật khẩu, lịch sử đặt giá với Firebase thật rồi chụp lại ảnh. · Vướng: máy chưa có `google-services.json` thật; máy ảo không đủ RAM để chạy cùng trình giả lập Firebase.

### Ngày 17 — 01/01/2027
- **Khang** — Đã làm: chạy đủ 5 chức năng auth trên app với trình giả lập Firebase (43 bước: đăng ký, xác minh email, đăng nhập, ghi nhớ, OTP, quên mật khẩu, cả các trường hợp sai), chụp 8 ảnh cho báo cáo. Sửa 1 lỗi tìm ra: nhập lại đúng mà chữ báo lỗi đỏ không mất ở cả 5 form auth; thêm 5 test. · Tiếp theo: chạy với Firebase thật, chụp 2 ảnh email, bật Phone + số thử, đăng rules mới, tạo index `bids.bidderId`. · Vướng: máy chưa có file Firebase và Android SDK.

### Ngày 18 — 02/01/2027
- **Khang** — Đã làm: chạy 5 chức năng auth với Firebase thật (project `dau-gia-app-hutech`) trên máy ảo Android 16: đăng ký, xác minh qua email thật, đăng nhập, ghi nhớ, OTP bằng số thử, đặt lại mật khẩu; chụp lại 6 ảnh và thêm 2 ảnh email cho báo cáo. Tìm ra project Firebase mới chặn SMS tới mọi nước, bổ sung bước SMS region policy vào `docs/FIREBASE_SETUP.md`. · Tiếp theo: merge PR #11, #12; nhóm chốt project Firebase dùng chung rồi chạy thử 3 module còn lại; quay video demo. · Vướng: tài khoản Khang chưa được thêm vào `dau-gia-app-23d60`; chưa thử SMS thật.
