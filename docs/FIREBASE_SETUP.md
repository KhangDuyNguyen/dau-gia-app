# Cấu hình Firebase (trưởng nhóm làm một lần)

Các thành viên khác **không cần** làm file này; chỉ cần nhận `firebase_options.dart`
và `google-services.json` (chạy iOS thì thêm `GoogleService-Info.plist`) qua nhóm chat
riêng, và gửi mã SHA-1 của máy mình (mục 6).

> **Hiện trạng 22/12** (theo `FIREBASE_READY.md` của Dương): đã có project
> `dau-gia-app-23d60`, đã bật Email/Password, đã tạo Firestore ở `asia-southeast1`, đã
> đăng ký app Android và iOS. **Không tạo project mới**, chỉ làm tiếp:
>
> 1. Dương thêm cả nhóm vào project: **Project settings → Users and permissions → Add member**.
> 2. Bật **Phone**, thêm số thử và cho phép SMS tới Việt Nam (mục 2).
> 3. Đăng lại `firestore.rules` vì có rule mới (đổi lần cuối 26/12), rồi tạo index `bids.bidderId` (mục 3).
> 4. Thêm SHA-1/SHA-256 của từng máy (mục 6), gửi lại file cấu hình (mục 7).
>
> **Cập nhật 02/01/2027:** tài khoản của Khang chưa được thêm vào `dau-gia-app-23d60`, nên
> Khang dùng project riêng `dau-gia-app-hutech` để chạy thử module auth. Project này đã làm
> xong mục 1–3, đã đăng ký app Android và SHA của máy Khang. Bốn việc ở trên vẫn cần làm nếu
> nhóm dùng tiếp `dau-gia-app-23d60`.

## 1. Tạo project

1. Mở https://console.firebase.google.com và đăng nhập Google.
2. **Create a project** → tên `dau-gia-app` → có thể tắt Google Analytics → **Create project**.
3. Ghi lại **Project ID** (ví dụ `dau-gia-app-1a2b3`) — dùng ở bước 5.

## 2. Bật Authentication

1. Menu trái **Build → Authentication → Get started**.
2. Tab **Sign-in method**:
   - **Email/Password** → bật công tắc đầu tiên (Email/Password), *không* cần bật "Email link" → **Save**.
   - **Phone** → **Enable** → **Save**.
3. Trong mục Phone, phần **Phone numbers for testing**, thêm số thử để demo không tốn SMS,
   ví dụ `+84 900 000 001` với mã `123456`. Số thử chạy được cả khi project ở gói miễn phí;
   SMS thật có thể bị giới hạn hoặc yêu cầu bật thanh toán. Nếu video demo dùng số thử thì ghi rõ trong báo cáo.
   Chạy app bằng `flutter run --dart-define=PHONE_TEST_MODE=true` để bỏ qua bước kiểm tra
   app (Play Integrity / reCAPTCHA) khi dùng số thử trên máy ảo. Ở chế độ này số thật không nhận SMS.
   Ô nhập SĐT nhận cả số VN (`0900000001`) lẫn số quốc tế dạng `+1 650-555-3434`.
4. Tab **Settings** → **SMS region policy** → giữ **Allow**, chọn **Vietnam (VN)** → **Save**.
   Project mới để trống danh sách này nên chặn mọi số, kể cả số thử; khi đó app báo "Phương thức
   đăng nhập này chưa được bật trong Firebase." dù đã bật Phone.
5. Tab **Templates** → biểu tượng ngôn ngữ → chọn **Vietnamese** để email xác minh/đặt lại mật khẩu bằng tiếng Việt.

## 3. Tạo Firestore

1. **Build → Firestore Database → Create database**.
2. Location: `asia-southeast1 (Singapore)` (không đổi được sau này).
3. Chọn **Start in production mode** → **Create**.
4. Tab **Rules** → xóa nội dung cũ → dán toàn bộ file [`firestore.rules`](../firestore.rules) → **Publish**.
5. Index cho màn hình **Lịch sử đặt giá của tôi** (module profile): tab **Indexes** →
   **Automatic** (trước đây tên là *Single field*) → **Add exemption** → Collection ID `bids`,
   Field path `bidderId`, chọn cả **Collection** lẫn **Collection group** → **Next** → bật
   **Ascending** ở cột **Collection group scope** → **Save** (đợi vài phút cho index chạy xong).
   Cấu hình giống hệt có trong [`firestore.indexes.json`](../firestore.indexes.json).
   Nếu quên bước này, màn hình sẽ báo lỗi kèm đường link tạo index (mở link là tạo được).

### Kiểm tra rules trước khi đăng

Sửa `firestore.rules` thì chạy lệnh dưới ở thư mục gốc của dự án. Lệnh mở trình giả lập
Firestore ngay trên máy (không đụng tới project thật), thử 32 tình huống được phép và bị
chặn, rồi tự tắt. Cần Java 25 và Node 22 trở lên; lần đầu tải khoảng 180 MB.

```powershell
npx firebase-tools@16 emulators:exec --only firestore --project demo-dau-gia --config firebase.emulator.json "node --test tools/test_rules.mjs"
```

## 4. Cài công cụ dòng lệnh (PowerShell)

```powershell
npm install -g firebase-tools
```

```powershell
firebase login
```

```powershell
dart pub global activate flutterfire_cli
```

Thêm thư mục chứa lệnh `flutterfire` vào PATH (chỉ làm một lần, mở lại PowerShell sau đó):

```powershell
[Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path","User") + ";$env:LOCALAPPDATA\Pub\Cache\bin", "User")
```

## 5. Kết nối app với Firebase

Trong thư mục project:

```powershell
flutterfire configure --project=<PROJECT_ID> --platforms=android,ios
```

Lệnh này tạo/sửa:

| File | Commit? |
|---|---|
| `lib/firebase_options.dart` | **Không** (đã có trong .gitignore) |
| `android/app/google-services.json` | **Không** (đã có trong .gitignore) |
| `ios/Runner/GoogleService-Info.plist` | **Không** (đã có trong .gitignore) |
| `firebase.json` | **Không** (đã có trong .gitignore) |
| `android/settings.gradle.kts`, `android/app/build.gradle.kts` (thêm plugin google-services) | **Có** |

Kiểm tra trước khi commit: `git status` không được liệt kê các file "Không" ở trên.

## 6. Thêm SHA-1 / SHA-256 (bắt buộc cho đăng nhập OTP trên Android)

Mỗi máy tính có một debug keystore riêng, nên **mỗi thành viên** lấy mã của máy mình:

```powershell
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

(Nếu không có lệnh `keytool`, dùng bản đi kèm Android Studio:
`& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" ...` với cùng tham số.)

Gửi dòng `SHA1:` và `SHA256:` cho trưởng nhóm. Trưởng nhóm vào **Project settings (bánh răng) →
General → Your apps → app Android → Add fingerprint**, thêm từng mã, rồi tải lại
`google-services.json` và gửi lại cho cả nhóm.

Máy ảo Android dùng để thử OTP nên là bản có **Google Play** (biểu tượng Play Store khi tạo AVD).

### Đăng nhập OTP trên iOS (làm trên máy Mac)

iOS Simulator không nhận được thông báo đẩy nên Firebase chuyển sang reCAPTCHA và cần một
URL scheme để quay lại app. Thiếu bước này, app có thể tắt đột ngột khi bấm gửi mã.

1. **Project settings → General → Your apps → app iOS** → chép **Encoded App ID**
   (dạng `app-1-...-ios-...`).
2. Mở `ios/Runner.xcworkspace` bằng Xcode → target **Runner → Info → URL Types → +** →
   dán vào ô **URL Schemes**.
3. Commit thay đổi của `ios/Runner/Info.plist` (App ID không phải key bí mật).

## 7. Gửi file cho nhóm

Gửi `lib/firebase_options.dart`, `android/app/google-services.json` và (cho bạn chạy iOS)
`ios/Runner/GoogleService-Info.plist` vào nhóm chat riêng.
Không đăng lên GitHub, issue, PR hay nhóm công khai.
