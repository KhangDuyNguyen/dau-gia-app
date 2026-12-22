# Cấu hình Firebase (trưởng nhóm làm một lần)

Các thành viên khác **không cần** làm file này; chỉ cần nhận `firebase_options.dart`
và `google-services.json` qua nhóm chat riêng, và gửi mã SHA-1 của máy mình (mục 6).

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
4. Tab **Templates** → biểu tượng ngôn ngữ → chọn **Vietnamese** để email xác minh/đặt lại mật khẩu bằng tiếng Việt.

## 3. Tạo Firestore

1. **Build → Firestore Database → Create database**.
2. Location: `asia-southeast1 (Singapore)` (không đổi được sau này).
3. Chọn **Start in production mode** → **Create**.
4. Tab **Rules** → xóa nội dung cũ → dán toàn bộ file [`firestore.rules`](../firestore.rules) → **Publish**.
5. Index cho màn hình **Lịch sử đặt giá của tôi** (module profile): tab **Indexes** →
   **Single field** → **Add exemption** → Collection ID `bids`, Field path `bidderId` →
   bật **Collection group scope / Ascending** → **Save** (đợi vài phút cho index chạy xong).
   Cấu hình giống hệt có trong [`firestore.indexes.json`](../firestore.indexes.json).
   Nếu quên bước này, màn hình sẽ báo lỗi kèm đường link tạo index (mở link là tạo được).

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
flutterfire configure --project=<PROJECT_ID> --platforms=android
```

Lệnh này tạo/sửa:

| File | Commit? |
|---|---|
| `lib/firebase_options.dart` | **Không** (đã có trong .gitignore) |
| `android/app/google-services.json` | **Không** (đã có trong .gitignore) |
| `firebase.json` | **Không** (đã có trong .gitignore) |
| `android/settings.gradle.kts`, `android/app/build.gradle.kts` (thêm plugin google-services) | **Có** |

Kiểm tra trước khi commit: `git status` không được liệt kê ba file "Không" ở trên.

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

## 7. Gửi file cho nhóm

Gửi `lib/firebase_options.dart` và `android/app/google-services.json` vào nhóm chat riêng.
Không đăng lên GitHub, issue, PR hay nhóm công khai.
