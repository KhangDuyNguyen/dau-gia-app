# Ứng dụng Đấu giá Trực tuyến (dau_gia_app)

Đồ án môn **Lập trình trên thiết bị di động (CMP177)** — HUTECH. Nhóm 4 thành viên.

Ứng dụng Android và iOS viết bằng Flutter cho phép người dùng đăng sản phẩm, tìm kiếm và
đấu giá **thời gian thực**: khi một người đặt giá, màn hình của mọi người đang xem
phiên đó cập nhật ngay, không cần tải lại.

> Trạng thái (02/01): code của cả 4 module đã ghép chung và đã thử nhiều máy cùng lúc bằng
> trình giả lập Firebase, chạy đúng `firestore.rules`. Module auth đã chạy với Firebase thật
> trên Android 16. **Ba module còn lại chưa chạy với Firebase thật** nên vẫn ghi *Chưa hoàn thiện*.

## Công nghệ

| Thành phần | Công nghệ | Mục đích |
|---|---|---|
| Ngôn ngữ / UI | Flutter, Dart (null-safety) | Xây dựng app Android và iOS |
| Quản lý trạng thái | provider | Chia sẻ trạng thái đăng nhập, bộ lọc, cài đặt |
| Điều hướng | go_router | Route theo đường dẫn, truyền tham số `/auction/:id` |
| Xác thực | Firebase Authentication | Đăng ký email + link xác minh, OTP số điện thoại, quên mật khẩu |
| Cơ sở dữ liệu | Cloud Firestore | Lưu người dùng, phiên đấu giá, lượt đặt giá |
| Thời gian thực | Firestore `snapshots()` | Cập nhật giá/lịch sử giá ngay lập tức |
| Chống đặt giá trùng | Firestore transaction + `firestore.rules` | Hai người đặt cùng lúc chỉ một người thắng |
| Ảnh | image_picker, flutter_image_compress | Chọn ảnh, nén < 300KB, lưu base64 (không dùng Storage) |
| Lưu cục bộ | shared_preferences | Cài đặt giao diện, email gần nhất |
| Lưu cục bộ | sqflite, path | Bảng `favorites` (yêu thích) và `recent_views` (xem gần đây) |
| Định dạng | intl | Tiền VND, ngày giờ |
| Kiểm thử | flutter_test, fake_cloud_firestore, sqflite_common_ffi, Firebase Emulator | Test model, validator, CRUD sqflite và luồng đặt giá nhiều máy với Firestore giả (`flutter test`); kiểm tra `firestore.rules` (`tools/test_rules.mjs`) |

Không dùng Cloud Functions: khi hết giờ, client đóng phiên bằng transaction
(chỉ đóng nếu `endTime` đã qua và phiên chưa đóng). Rules cho phép việc này.

## Cấu trúc thư mục

```
lib/
  core/        theme, routes, constants, utils, widgets dùng chung
  models/      user_model, auction_model, bid_model (toMap/fromMap)
  services/    interface (abstract class) cho từng service
    firebase/  cài đặt bằng Firebase (mỗi người làm file của mình)
    local/     cài đặt sqflite
  providers/   ChangeNotifier cho UI
  features/
    auth/      đăng ký, đăng nhập, OTP, quên mật khẩu         (Khang)
    auction/   danh sách, tìm kiếm, tạo, chi tiết            (Đạt)
    bidding/   đặt giá, đếm ngược, lịch sử giá, kết thúc phiên (Dương)
    profile/   hồ sơ, đấu giá của tôi, yêu thích, cài đặt     (Hoàng)
  main.dart
firestore.rules  luật bảo mật Firestore
docs/            TASKS.md (phân công), DAILY_LOG.md (nhật ký), FIREBASE_SETUP.md
```

Mỗi module khai báo route trong `features/<module>/<module>_routes.dart`, nên mỗi
người hầu như chỉ sửa file trong thư mục của mình.

## Cách chạy (Windows, PowerShell)

Yêu cầu: Flutter SDK, Android Studio (Android SDK + một máy ảo Android) hoặc điện
thoại Android bật USB debugging. Kiểm tra bằng `flutter doctor`.

```powershell
git clone https://github.com/KhangDuyNguyen/dau-gia-app.git
cd dau-gia-app
git checkout develop
flutter pub get
```

### Lấy file cấu hình Firebase (bắt buộc)

Các file sau **không có trên Git** vì chứa key của project Firebase:

| File | Đặt ở đâu |
|---|---|
| `firebase_options.dart` | `lib\firebase_options.dart` |
| `google-services.json` | `android\app\google-services.json` (thiếu file này thì không build được Android) |
| `GoogleService-Info.plist` | `ios\Runner\GoogleService-Info.plist` (chỉ cần khi chạy iOS) |

Dương (người tạo project Firebase) hoặc trưởng nhóm gửi các file này qua **nhóm chat
riêng** của nhóm. Tải về và chép vào đúng vị trí trên. Không gửi lên Git, issue hay nơi
công khai.

Nếu chỉ muốn chạy `flutter analyze` khi chưa có file thật:

```powershell
Copy-Item lib\firebase_options.example.dart lib\firebase_options.dart
```

(App sẽ không kết nối Firebase được với file mẫu.)

### Chạy app

```powershell
flutter emulators
flutter emulators --launch <ten_may_ao>
flutter run
```

Chạy iOS cần máy Mac có Xcode: mở iOS Simulator rồi `flutter run`. Đăng nhập OTP trên iOS
cần thêm một bước, xem [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md) mục 6.

Chạy kiểm tra trước khi push:

```powershell
flutter analyze
flutter test
```

Có sửa `firestore.rules` thì chạy thêm phần kiểm tra rules ở
[docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md) mục 3.

Demo đăng nhập OTP bằng **số điện thoại test** của Firebase (không gửi SMS thật, chạy
được trên máy ảo; số test khai báo theo [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md) mục 2):

```powershell
flutter run --dart-define=PHONE_TEST_MODE=true
```

## Quy ước Git

- Nhánh `main`: bản ổn định để demo/nộp. Nhánh `develop`: tích hợp hằng ngày.
- Mỗi người làm trên nhánh riêng, tạo từ `develop`:

  | Thành viên | Nhánh |
  |---|---|
  | Khang | `feature/khang-auth` |
  | Đạt | `feature/dat-auction` |
  | Dương | `feature/bidding-module-duong` |
  | Hoàng | `feature/hoang-profile` |

- Commit nhỏ, message rõ ràng theo dạng `loại(module): mô tả`, ví dụ
  `feat(auth): thêm màn hình nhập OTP`, `fix(bidding): sửa lỗi đếm ngược`.
  Loại: `feat`, `fix`, `refactor`, `docs`, `style`, `test`, `chore`.
- Mỗi người push **ít nhất 1 lần mỗi ngày làm việc**:
  `git push origin <nhánh của mình>`.
- Mỗi tối tạo **Pull Request vào `develop`**; trưởng nhóm review và merge.
- Trước khi bắt đầu hôm sau: `git pull origin develop` (đang ở nhánh của mình).
- Mỗi người chỉ commit bằng **tài khoản Git của chính mình**. Không commit thay người khác.
  ```powershell
  git config user.name "Ho Ten Cua Ban"
  git config user.email "email-github-cua-ban@example.com"
  ```
- **Không commit key bí mật** (`firebase_options.dart`, `google-services.json`, `.env`).
- Chạy `flutter analyze` (và `flutter test`) trước khi push; không push khi còn lỗi.

Lần đầu tạo nhánh của mình:

```powershell
git checkout develop
git pull origin develop
git checkout -b feature/<ten>-<module>
git push -u origin feature/<ten>-<module>
```

## Phân công

| Thành viên | Vai trò | Module | Phạm vi chính |
|---|---|---|---|
| Nguyễn Duy Khang | Trưởng nhóm | auth | Đăng ký + xác minh email, OTP SĐT, đăng nhập/đăng xuất, quên mật khẩu, review & merge PR |
| Đạt | Thành viên | auction | Danh sách, tìm kiếm/lọc, đăng sản phẩm (ảnh URL/base64), chi tiết sản phẩm |
| Dương | Thành viên | bidding | Đặt giá bằng transaction, cập nhật realtime, đồng hồ đếm ngược, lịch sử giá, kết thúc phiên |
| Hoàng | Thành viên | profile | Xem/sửa hồ sơ, đấu giá của tôi, yêu thích + đã xem gần đây (sqflite), cài đặt |

Chi tiết từng ngày: [docs/TASKS.md](docs/TASKS.md). Nhật ký: [docs/DAILY_LOG.md](docs/DAILY_LOG.md).

## Bảng chức năng

| STT | Module | Chức năng | Trạng thái |
|---|---|---|---|
| 1 | Khung dự án | Cấu trúc thư mục, theme, route, model, interface service, rules mẫu | Hoàn thành |
| 2 | auth | Đăng ký tài khoản bằng email | Hoàn thành (đã chạy với Firebase thật trên Android 16, 02/01) |
| 3 | auth | Xác thực email qua link xác minh | Hoàn thành (đã chạy với Firebase thật trên Android 16, 02/01) |
| 4 | auth | Đăng nhập bằng số điện thoại + mã OTP | Hoàn thành với số thử nghiệm của Firebase (đã chạy với Firebase thật trên Android 16, 02/01); chưa thử SMS thật |
| 5 | auth | Đăng nhập email / đăng xuất / ghi nhớ đăng nhập | Hoàn thành (đã chạy với Firebase thật trên Android 16, 02/01) |
| 6 | auth | Quên mật khẩu (gửi email đặt lại) | Hoàn thành (đã chạy với Firebase thật trên Android 16, 02/01) |
| 7 | auction | Đăng sản phẩm đấu giá (ảnh URL hoặc base64 < 300KB) | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 8 | auction | Xem danh sách phiên đấu giá (realtime) | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 9 | auction | Tìm kiếm, lọc, sắp xếp | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 10 | auction | Xem chi tiết sản phẩm | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 11 | bidding | Đặt giá (Firestore transaction) | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 12 | bidding | Cập nhật giá thời gian thực trên nhiều máy | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 13 | bidding | Đồng hồ đếm ngược | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 14 | bidding | Lịch sử đặt giá | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 15 | bidding | Kết thúc phiên khi hết giờ, xác định người thắng | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 16 | profile | Xem hồ sơ người dùng (realtime `users/{uid}`) | Chưa hoàn thiện (đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu; chưa chạy với Firebase thật) |
| 17 | profile | Sửa tên, SĐT, địa chỉ, ảnh đại diện (nén < 100KB, base64 hoặc URL) | Chưa hoàn thiện (đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu; chưa chạy với Firebase thật) |
| 18 | profile | Đổi mật khẩu (xác thực lại bằng mật khẩu cũ) | Chưa hoàn thiện (đã code, test tự động qua; chưa chạy với Firebase thật) |
| 19 | profile | Phiên đấu giá của tôi (các phiên mình đăng, lọc theo trạng thái, người thắng) | Chưa hoàn thiện (đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu; chưa chạy với Firebase thật) |
| 20 | profile | Lịch sử đặt giá của tôi (đang dẫn đầu / bị vượt / thắng / thua) | Chưa hoàn thiện (đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu; cần index `bids.bidderId` trên Firebase) |
| 21 | profile | Yêu thích + xem gần đây (sqflite, CRUD), nút tim trên thẻ sản phẩm | Hoàn thành |
| 22 | profile | Cài đặt sáng/tối (shared_preferences), đăng xuất | Chưa hoàn thiện (đã code, đã chạy thử trên máy ảo với dữ liệu mẫu; chưa chạy với Firebase thật) |

## Firebase

Hướng dẫn tạo project, bật Authentication, Firestore và chạy `flutterfire configure`:
[docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md). Luật bảo mật: [firestore.rules](firestore.rules).
