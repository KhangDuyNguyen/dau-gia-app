# BẢN NHÁP BÁO CÁO ĐỒ ÁN

> Bản nháp do Hoàng soạn, phần module profile đã viết đủ; phần của các module khác
> để khung cho từng bạn điền. Những chỗ `[...]` là thông tin cần điền.
> Ảnh lấy từ `docs/screenshots/` (danh sách tên file ở `docs/screenshots/README.md`).

---

## TRANG BÌA

**TRƯỜNG ĐẠI HỌC CÔNG NGHỆ TP.HCM (HUTECH)**
**KHOA [...]**

**ĐỒ ÁN MÔN HỌC: LẬP TRÌNH TRÊN THIẾT BỊ DI ĐỘNG (CMP177)**

**ĐỀ TÀI: ỨNG DỤNG ĐẤU GIÁ TRỰC TUYẾN**

| | |
|---|---|
| Giảng viên hướng dẫn | [...] |
| Lớp | [...] |
| Nhóm | [...] |

| STT | Họ tên | MSSV | Vai trò / module |
|---|---|---|---|
| 1 | Nguyễn Duy Khang | [...] | Trưởng nhóm — auth |
| 2 | Nguyễn Hữu Đạt | [...] | auction |
| 3 | [Dương — họ tên đầy đủ] | [...] | bidding |
| 4 | Trần Huy Hoàng | [...] | profile |

TP. Hồ Chí Minh, tháng 12/2026

---

## 2. NỘI DUNG

### 2.1. Tổng hợp công nghệ, mã nguồn và chức năng

**Mã nguồn:** https://github.com/KhangDuyNguyen/dau-gia-app

**Công nghệ sử dụng**

| Thành phần | Công nghệ | Dùng để |
|---|---|---|
| Ngôn ngữ / giao diện | Flutter, Dart | Xây dựng app Android và iOS |
| Quản lý trạng thái | provider | Chia sẻ trạng thái đăng nhập, yêu thích, cài đặt |
| Điều hướng | go_router | Chuyển màn hình theo đường dẫn, truyền id phiên |
| Xác thực | Firebase Authentication | Đăng ký/đăng nhập email, OTP SĐT, quên/đổi mật khẩu |
| Cơ sở dữ liệu | Cloud Firestore | Người dùng, phiên đấu giá, lượt đặt giá |
| Thời gian thực | Firestore `snapshots()` | Giá, lịch sử giá, hồ sơ tự cập nhật |
| Chống đặt giá trùng | Firestore transaction + rules | Hai người đặt cùng lúc chỉ một người thắng |
| Ảnh | image_picker, flutter_image_compress | Chọn/chụp ảnh, nén, lưu base64 |
| Lưu cục bộ | shared_preferences | Giao diện sáng/tối, email gần nhất |
| Lưu cục bộ | sqflite | Yêu thích, xem gần đây |
| Định dạng | intl | Tiền VND, ngày giờ |
| Kiểm thử | flutter_test, fake_cloud_firestore, sqflite_common_ffi, Firebase Emulator | Test tự động, kiểm tra rules, thử nhiều máy |

**Bảng chức năng**

> Cập nhật lại cột Trạng thái theo README ngay trước khi nộp.

| STT | Module | Chức năng | Người làm | Trạng thái |
|---|---|---|---|---|
| 1 | auth | Đăng ký bằng email | Khang | Hoàn thành, đã chạy với Firebase thật trên Android |
| 2 | auth | Xác thực email qua link | Khang | Hoàn thành, đã chạy với Firebase thật trên Android |
| 3 | auth | Đăng nhập SĐT + OTP | Khang | Hoàn thành với số thử nghiệm của Firebase, chưa thử SMS thật |
| 4 | auth | Đăng nhập / đăng xuất / ghi nhớ đăng nhập | Khang | Hoàn thành, đã chạy với Firebase thật trên Android |
| 5 | auth | Quên mật khẩu | Khang | Hoàn thành, đã chạy với Firebase thật trên Android |
| 6 | auction | Đăng sản phẩm đấu giá | Đạt | Đã code, test tự động qua, chưa chạy với Firebase thật |
| 7 | auction | Danh sách phiên (realtime) | Đạt | Đã code, test tự động qua, chưa chạy với Firebase thật |
| 8 | auction | Tìm kiếm, lọc, sắp xếp | Đạt | Đã code, test tự động qua, chưa chạy với Firebase thật |
| 9 | auction | Chi tiết sản phẩm | Đạt | Đã code, test tự động qua, chưa chạy với Firebase thật |
| 10 | bidding | Đặt giá (transaction) | Dương | [...] |
| 11 | bidding | Cập nhật giá realtime nhiều máy | Dương | [...] |
| 12 | bidding | Đồng hồ đếm ngược | Dương | [...] |
| 13 | bidding | Lịch sử đặt giá của phiên | Dương | [...] |
| 14 | bidding | Kết thúc phiên, xác định người thắng | Dương | [...] |
| 15 | profile | Xem hồ sơ người dùng | Hoàng | Đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu, chưa chạy với Firebase thật |
| 16 | profile | Sửa hồ sơ, đổi ảnh đại diện | Hoàng | Đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu, chưa chạy với Firebase thật |
| 17 | profile | Đổi mật khẩu | Hoàng | Đã code, test tự động qua, chưa chạy với Firebase thật |
| 18 | profile | Phiên đấu giá của tôi | Hoàng | Đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu, chưa chạy với Firebase thật |
| 19 | profile | Lịch sử đặt giá của tôi | Hoàng | Đã code, test tự động qua, đã chạy thử trên máy ảo với dữ liệu mẫu, cần tạo index `bids.bidderId` trên Firebase |
| 20 | profile | Yêu thích, xem gần đây (sqflite), nút tim | Hoàng | Hoàn thành (test CRUD tự động qua, đã chạy thử trên máy ảo) |
| 21 | profile | Cài đặt sáng/tối, đăng xuất | Hoàng | Đã code, đã chạy thử trên máy ảo với dữ liệu mẫu, chưa chạy với Firebase thật |

### 2.2. Minh họa chức năng

> Ảnh của module auth (2.2.1–2.2.5) chụp ngày 02/01/2027 trên máy ảo Android 16, nối với
> Firebase thật; địa chỉ email và mã trong link đã được che. Riêng ảnh form Đăng ký và ảnh báo
> sai mật khẩu chụp ngày 01/01/2027 trên trình duyệt với trình giả lập Firebase.

#### 2.2.1. Đăng ký bằng email

![Form đăng ký](screenshots/auth_01_dang_ky.png)
![Báo lỗi nhập liệu](screenshots/auth_02_dang_ky_loi.png)

- **Cách thao tác:** ở màn Đăng nhập bấm **Chưa có tài khoản? Đăng ký** → nhập họ tên,
  email, mật khẩu (ít nhất 8 ký tự), nhập lại mật khẩu → **Đăng ký**.
- **Kết quả:** app tạo tài khoản Firebase, gửi link xác minh tới email, lưu hồ sơ vào
  `users/{uid}` rồi chuyển sang màn chờ xác minh. Nhập thiếu hoặc sai (email sai định dạng,
  mật khẩu ngắn, hai mật khẩu không khớp) thì báo lỗi dưới từng ô và không gửi đi. Email đã
  có người dùng thì báo "Email này đã được đăng ký. Hãy đăng nhập hoặc dùng email khác."

#### 2.2.2. Xác thực email qua link

![Màn chờ xác minh](screenshots/auth_03_cho_xac_minh.png)
![Email xác minh](screenshots/auth_04_email_xac_minh.png)

- **Cách thao tác:** mở email, bấm link xác minh rồi quay lại app. Không thấy email thì bấm
  **Gửi lại email xác minh** (mỗi lần gửi cách nhau 60 giây).
- **Kết quả:** app tự kiểm tra mỗi 4 giây và vào Trang chủ khi link đã được bấm; bấm **Tôi đã
  xác minh** để kiểm tra ngay. Chưa xác minh thì app luôn dừng ở màn này, kể cả khi tắt app
  mở lại.

#### 2.2.3. Đăng nhập bằng số điện thoại và mã OTP

![Nhập số điện thoại](screenshots/auth_05_nhap_sdt.png)
![Nhập mã OTP](screenshots/auth_06_nhap_otp.png)

- **Cách thao tác:** ở màn Đăng nhập bấm **Đăng nhập bằng số điện thoại (OTP)** → nhập số
  điện thoại → **Gửi mã OTP** → nhập mã 6 chữ số → **Xác nhận**. Sau 60 giây bấm được
  **Gửi lại mã**.
- **Kết quả:** đúng mã thì vào Trang chủ. Lần đăng nhập đầu tiên app tự tạo hồ sơ với tên
  dạng "Người dùng 001" (3 số cuối) để không lộ số điện thoại cho người khác. Sai mã thì báo
  "Mã OTP không đúng." và cho nhập lại. Ảnh chụp ở chế độ demo: dùng số điện thoại thử
  nghiệm, không có SMS thật. [Video demo dùng số thật thì sửa lại câu này.]

#### 2.2.4. Đăng nhập, đăng xuất, ghi nhớ đăng nhập

![Đăng nhập](screenshots/auth_07_dang_nhap.png)
![Báo sai mật khẩu](screenshots/auth_08_sai_mat_khau.png)

- **Cách thao tác:** nhập email, mật khẩu → **Đăng nhập**. Ô **Ghi nhớ đăng nhập** bật sẵn,
  bỏ chọn khi dùng chung máy. Đăng xuất: tab Hồ sơ → **Đăng xuất** → **Đăng xuất** trong hộp
  thoại.
- **Kết quả:** đúng thì vào Trang chủ. Sai thì báo "Email hoặc mật khẩu không đúng.", không
  nói sai ở đâu để không lộ email nào đã đăng ký. Bật ghi nhớ thì mở lại app là vào thẳng
  Trang chủ; tắt ghi nhớ thì lần mở sau phải đăng nhập lại, email gần nhất được điền sẵn
  (lưu bằng shared_preferences).

#### 2.2.5. Quên mật khẩu

![Quên mật khẩu](screenshots/auth_09_quen_mat_khau.png)
![Email đặt lại mật khẩu](screenshots/auth_10_email_dat_lai.png)

- **Cách thao tác:** ở màn Đăng nhập bấm **Quên mật khẩu?** → nhập email → **Gửi link đặt
  lại** → mở email, bấm link và đặt mật khẩu mới trên trang của Firebase.
- **Kết quả:** app báo đã gửi email "nếu email này đã đăng ký", nên người lạ không dò được
  email nào có tài khoản. Lần đăng nhập sau dùng mật khẩu mới.

#### 2.2.6. Đăng sản phẩm đấu giá

![Form đăng sản phẩm](screenshots/auction_01_dang_san_pham.png)
![Báo lỗi nhập liệu](screenshots/auction_02_bao_loi.png)

- **Cách thao tác:** ở tab Đấu giá bấm **Đăng sản phẩm** → chọn ảnh (**Thư viện**,
  **Chụp ảnh** hoặc **Dán URL**, có thể bỏ trống) → nhập tên, mô tả, danh mục, giá khởi
  điểm, bước giá → chọn thời gian kết thúc (chip **+1 giờ** … **+7 ngày** hoặc tự chọn
  ngày giờ) → **Đăng sản phẩm**.
- **Kết quả:** ảnh được nén dưới 300KB và lưu base64 cùng phiên; app báo "Đã đăng sản phẩm
  đấu giá" rồi mở màn chi tiết. Nhập thiếu hoặc sai (bước giá lớn hơn giá khởi điểm, thời
  gian kết thúc dưới 5 phút hoặc quá 30 ngày...) thì báo lỗi và không lưu.

#### 2.2.7. Danh sách phiên đấu giá

![Danh sách phiên](screenshots/auction_03_danh_sach.png)

- **Cách thao tác:** đăng nhập, mở tab **Đấu giá**; bấm chip danh mục để lọc nhanh, bấm
  biểu tượng sắp xếp để đổi thứ tự.
- **Kết quả:** lưới thẻ các phiên đang diễn ra, mỗi thẻ có ảnh, tên, giá hiện tại, thời gian
  còn lại và số lượt đặt. Danh sách tự cập nhật khi có phiên mới hoặc có người đặt giá;
  phiên hết giờ tự rời khỏi danh sách.

#### 2.2.8. Tìm kiếm, lọc, sắp xếp

![Tìm kiếm](screenshots/auction_04_tim_kiem.png)
![Lọc theo khoảng giá](screenshots/auction_05_khoang_gia.png)

- **Cách thao tác:** ở tab Đấu giá bấm biểu tượng kính lúp → gõ tên sản phẩm → chọn trạng
  thái, danh mục, khoảng giá (**Từ** / **Đến**, bỏ trống nếu không giới hạn), kiểu sắp xếp
  trên thanh lọc cuộn ngang → **Xóa lọc** để đặt lại.
- **Kết quả:** gõ không dấu vẫn tìm được ("dong ho" ra "Đồng hồ cổ"). Các điều kiện kết hợp
  được với nhau, màn hình ghi số phiên tìm thấy. Giá "từ" lớn hơn "đến" thì báo lỗi.

#### 2.2.9. Chi tiết sản phẩm; sửa, hủy, xóa phiên

![Chi tiết phiên](screenshots/auction_06_chi_tiet.png)
![Menu của chủ phiên](screenshots/auction_07_menu_chu_phien.png)

- **Cách thao tác:** bấm một thẻ sản phẩm để mở chi tiết, bấm ảnh để xem lớn. Chủ phiên bấm
  menu **⋮** → **Sửa phiên**, **Hủy phiên** hoặc **Xóa phiên**.
- **Kết quả:** hiện ảnh, trạng thái, danh mục, giá, người bán, thời gian, mô tả và phần đặt
  giá, tất cả tự cập nhật. Hủy giữ lại phiên ở trạng thái "Đã hủy", còn xóa thì bỏ hẳn. Cả ba
  thao tác chỉ dùng được khi chưa có ai đặt giá; app kiểm tra trong transaction và
  `firestore.rules` chặn thêm một lớp.

#### 2.2.10 – 2.2.14. Module bidding

[Dương điền theo cùng mẫu: ảnh → Cách thao tác → Kết quả.]

#### 2.2.15. Xem hồ sơ người dùng

![Tab Hồ sơ](screenshots/profile_01_ho_so.png)

- **Cách thao tác:** đăng nhập, chọn tab **Hồ sơ** ở thanh dưới.
- **Kết quả:** hiện ảnh đại diện, họ tên, email, số điện thoại, địa chỉ của tài khoản.
  Khi hồ sơ được sửa (trên máy này hoặc máy khác), màn hình tự cập nhật không cần tải lại.

#### 2.2.16. Sửa hồ sơ, đổi ảnh đại diện

![Sửa hồ sơ](screenshots/profile_02_sua_ho_so.png)
![Chọn ảnh](screenshots/profile_03_chon_anh.png)

- **Cách thao tác:** ở tab Hồ sơ bấm **Sửa hồ sơ** → sửa họ tên, số điện thoại, địa chỉ →
  bấm biểu tượng máy ảnh trên ảnh đại diện → chọn **Chọn từ thư viện**, **Chụp ảnh**,
  **Nhập đường dẫn ảnh** hoặc **Xóa ảnh đại diện** → bấm **Lưu thay đổi**.
- **Kết quả:** ảnh được nén dưới 100KB rồi lưu cùng hồ sơ; app báo "Đã lưu hồ sơ" và quay
  về tab Hồ sơ với thông tin mới. Nhập sai (tên quá ngắn, SĐT sai định dạng, URL không
  phải http/https) thì ô nhập báo lỗi đỏ và không lưu.

#### 2.2.17. Đổi mật khẩu

![Đổi mật khẩu](screenshots/profile_04_doi_mat_khau.png)

- **Cách thao tác:** Hồ sơ → **Đổi mật khẩu** → nhập mật khẩu hiện tại, mật khẩu mới
  (ít nhất 8 ký tự), nhập lại mật khẩu mới → **Đổi mật khẩu**.
- **Kết quả:** đúng mật khẩu cũ thì báo "Đã đổi mật khẩu", lần đăng nhập sau dùng mật khẩu
  mới. Sai mật khẩu cũ thì báo "Mật khẩu hiện tại không đúng." Tài khoản đăng nhập bằng
  OTP không có mật khẩu nên màn hình chỉ hiện thông báo.

#### 2.2.18. Phiên đấu giá của tôi

![Phiên đấu giá của tôi](screenshots/profile_05_phien_cua_toi.png)

- **Cách thao tác:** Hồ sơ → **Phiên đấu giá của tôi**; bấm các chip **Tất cả / Đang diễn
  ra / Đã kết thúc / Đã hủy** để lọc; bấm một phiên để mở chi tiết; nút **Đăng sản phẩm**
  để tạo phiên mới.
- **Kết quả:** danh sách các phiên mình đăng, mới nhất trước, mỗi phiên có giá hiện tại,
  số lượt đặt, người đang dẫn đầu hoặc người thắng, giờ kết thúc. Có người đặt giá thì
  danh sách đổi ngay.

#### 2.2.19. Lịch sử đặt giá của tôi

![Lịch sử đặt giá](screenshots/profile_06_lich_su_dat_gia.png)
![Lịch sử sau khi kết thúc](screenshots/profile_07_lich_su_ket_thuc.png)

- **Cách thao tác:** đặt giá ở vài phiên → Hồ sơ → **Lịch sử đặt giá của tôi**.
- **Kết quả:** mỗi phiên đã tham gia hiện giá cao nhất mình đặt, số lần đặt, giá hiện tại
  và nhãn trạng thái: **Đang dẫn đầu** (xanh), **Bị vượt giá** (cam), **Thắng** (vàng),
  **Thua** hoặc **Phiên đã hủy** (xám). Khi người khác đặt giá cao hơn, nhãn đổi từ
  "Đang dẫn đầu" sang "Bị vượt giá" ngay. Cách tính nhãn và gom lượt đặt có test tự
  động; chưa thử trên hai máy với Firebase thật.

#### 2.2.20. Yêu thích, xem gần đây

![Nút tim](screenshots/profile_08_nut_tim.png)
![Yêu thích](screenshots/profile_09_yeu_thich.png)
![Xem gần đây](screenshots/profile_10_xem_gan_day.png)

- **Cách thao tác:** ở trang chủ bấm nút tim trên thẻ sản phẩm (hoặc trên màn chi tiết).
  Mở tab **Yêu thích**: tab con **Yêu thích** và **Xem gần đây**. Vuốt sang trái để xóa
  một dòng, bấm **Hoàn tác** để lấy lại; menu ⋮ để xóa hết.
- **Kết quả:** tim chuyển đỏ và phiên xuất hiện trong Yêu thích; mỗi lần mở chi tiết
  phiên, phiên đó lên đầu danh sách Xem gần đây (giữ tối đa 50 phiên) và giá trong mục
  Yêu thích được cập nhật. Dữ liệu lưu trong máy bằng sqflite nên tắt app mở lại vẫn còn.

#### 2.2.21. Cài đặt giao diện, đăng xuất

![Giao diện sáng](screenshots/profile_11_cai_dat_sang.png)
![Giao diện tối](screenshots/profile_12_cai_dat_toi.png)
![Đăng xuất](screenshots/profile_13_dang_xuat.png)

- **Cách thao tác:** Hồ sơ → biểu tượng bánh răng (**Cài đặt**) → chọn **Theo hệ thống /
  Sáng / Tối**; bấm **Đăng xuất** → **Đăng xuất** trong hộp thoại.
- **Kết quả:** giao diện đổi ngay và giữ nguyên khi mở lại app (lưu bằng
  shared_preferences). Đăng xuất đưa về màn hình đăng nhập.

### 2.3. Kiểm thử nhiều người dùng cùng lúc

Thử ngày 26/12 bằng trình giả lập Firebase chính thức của Google, chạy đúng
`firestore.rules` của app. Năm dòng đầu gọi thẳng phần đặt giá của app từ sáu kết nối riêng
(một người bán, năm người mua). Ba dòng cuối bấm trên màn hình app mở trong trình duyệt, mỗi
cửa sổ là một máy với một tài khoản riêng. **Chưa thử trên điện thoại với Firebase thật.**

| Tình huống | Số lần thử | Kết quả |
|---|---|---|
| 5 người đặt **cùng một giá** cùng lúc | 12 phiên | Mỗi phiên đúng một người được; 48 lượt còn lại đều được báo lý do |
| 5 người đặt giá **khác nhau** cùng lúc | 12 phiên | Người trả cao nhất luôn thắng |
| 5 người giằng co liên tục 6 giây | 1 phiên | 39 lượt báo thành công, server lưu đúng 39 lượt |
| 5 người đặt liên tục qua lúc hết giờ, rồi 6 máy cùng đóng phiên | 3 phiên | Không có lượt đặt nào sau giờ kết thúc; mỗi phiên chỉ một máy đóng được |
| Chủ phiên sửa giá, hủy hoặc xóa đúng lúc có người đặt giá | 30 phiên | Luôn chỉ một bên thành công |
| Hai người cùng bấm **Đặt nhanh**, người bán đang xem | 10 lần | Ba máy hiện cùng giá và người dẫn đầu; người chậm hơn được báo ngay |
| Một máy mất mạng rồi có mạng lại | 1 lần | Báo "Không có kết nối mạng"; có mạng lại thì tự cập nhật giá mới |
| Đồng hồ một máy chậm 3 phút | 1 lần | Máy đó đếm ngược sai, nhưng server vẫn chặn đặt giá sau giờ kết thúc |

Rules được kiểm tra riêng bằng `tools/test_rules.mjs`: 32 tình huống được phép và bị chặn
đều đúng, ví dụ chỉ chính chủ đọc được email và số điện thoại, giá mới phải cao hơn ít nhất
một bước giá, không ai đóng được phiên khi chưa hết giờ.

### 2.4. Kiểm thử đăng ký, đăng nhập

**Lượt 1 (01/01/2027)** dùng trình giả lập Firebase chính thức của Google (cả Authentication lẫn
Firestore, chạy đúng `firestore.rules` của app). App mở trong trình duyệt, sáu cửa sổ là sáu
máy riêng; mỗi bước bấm trên màn hình rồi đối chiếu với dữ liệu Firebase lưu lại. Cả 43 bước
kiểm tra đều đạt.

| Chức năng | Tình huống đã thử | Kết quả |
|---|---|---|
| Đăng ký | Bỏ trống, nhập sai, email đã có người dùng, nhập đúng | Chỉ nhập đúng mới tạo tài khoản; hồ sơ `users/{uid}` lưu đúng tên và email |
| Xác minh email | Bấm "Tôi đã xác minh" khi chưa mở link, gửi lại email, tắt app mở lại, mở link | Chưa mở link thì luôn bị giữ lại; mở link xong thì vài giây sau app tự vào Trang chủ |
| Đăng nhập | Sai mật khẩu, email lạ, chưa xác minh, tài khoản bị khóa, mất mạng, nhập đúng | Mỗi trường hợp báo đúng lý do; sai mật khẩu và email lạ báo giống hệt nhau |
| Ghi nhớ đăng nhập | Bật rồi mở lại app, tắt rồi mở lại app | Bật thì vào thẳng Trang chủ; tắt thì phải đăng nhập lại, email được điền sẵn |
| OTP số điện thoại | Số sai, mã sai, mã đúng, gửi lại mã, đăng nhập lần hai | Gửi lại được sau đúng 60 giây; lần hai vào đúng tài khoản cũ, không tạo trùng |
| Quên mật khẩu | Email lạ, email có tài khoản, đặt mật khẩu mới | Email lạ không bị lộ; mật khẩu cũ hết dùng được, mật khẩu mới vào được |

Lượt này tìm ra một lỗi và đã sửa: nhập sai rồi sửa lại đúng mà chữ báo lỗi đỏ vẫn còn cho
tới khi bấm nút lần nữa (cả năm form đăng ký, đăng nhập, OTP, quên mật khẩu).

**Lượt 2 (02/01/2027)** chạy với Firebase thật: app bản release trên máy ảo Android 16, một tài
khoản Gmail thật và số điện thoại thử nghiệm của Firebase.

| Chức năng | Kết quả với Firebase thật |
|---|---|
| Đăng ký | Tạo được tài khoản; hồ sơ `users/{uid}` có đủ tên, email, thời gian tạo |
| Xác minh email | Email về hộp thư Gmail trong vòng một phút; mở link xong app vào Trang chủ |
| Đăng nhập, đăng xuất | Vào được Trang chủ; đăng xuất thì về màn Đăng nhập, email được điền sẵn |
| Ghi nhớ đăng nhập | Bật thì mở lại app vào thẳng Trang chủ; tắt thì phải đăng nhập lại |
| OTP số điện thoại | Mã sai bị báo lỗi; mã đúng vào Trang chủ, hồ sơ mang tên "Người dùng 001" |
| Quên mật khẩu | Đặt lại qua link trong email rồi đăng nhập được bằng mật khẩu mới; link đã dùng thì không dùng lại được; email không tồn tại không bị lộ |

Lượt này lộ ra một chỗ thiếu trong cấu hình mà trình giả lập không có: project Firebase mới chặn
gửi SMS tới mọi nước, phải chọn Việt Nam ở mục SMS region policy thì OTP mới chạy.

**Chưa thử với Firebase thật:** nhận SMS thật trên điện thoại. Nhập sai mật khẩu, đăng ký trùng
email, gửi lại email và gửi lại mã OTP mới chỉ thử ở lượt 1.

---

## 3. KẾT LUẬN

### 3.1. Đã làm được

- [Mỗi bạn bổ sung phần module của mình.]
- Module auth: đăng ký có xác minh email, đăng nhập bằng email hoặc OTP số điện thoại, quên
  mật khẩu, ghi nhớ đăng nhập, tự chuyển màn hình theo trạng thái đăng nhập, mọi lỗi của
  Firebase đều báo bằng tiếng Việt. Có test tự động cho phần gọi Firebase (dùng bản giả) và
  cho từng màn hình; cả năm chức năng đã chạy với trình giả lập Firebase và với Firebase thật
  trên Android 16 (mục 2.4).
- Ghép bốn module: một test tự động mở ba máy cùng lúc và đi hết luồng đăng nhập (đăng ký
  email, mật khẩu, OTP) → đăng bán → đặt giá qua lại → hết giờ, kiểm tra mọi máy tự cập nhật
  giá và hiện đúng người thắng. Test dùng Firebase giả nên vẫn cần thử trên máy thật.
- Nhiều người đặt giá cùng lúc không bị sai giá hay trùng người thắng: đã thử 5 người cùng
  đặt trên trình giả lập Firebase với rules thật (mục 2.3).
- Module profile: xem/sửa hồ sơ realtime với ảnh đại diện nén nhỏ, đổi mật khẩu, theo dõi
  các phiên mình đăng và các phiên mình đã đặt giá kèm trạng thái, yêu thích và xem gần
  đây lưu cục bộ bằng sqflite, cài đặt sáng/tối, đăng xuất. Có test tự động cho phần lưu
  cục bộ, đọc/ghi hồ sơ, đổi mật khẩu, lịch sử đặt giá và kiểm tra dữ liệu nhập (dùng
  Firebase giả).

### 3.2. Còn hạn chế

- [Cập nhật theo kết quả chạy thử thật.]
- Đăng nhập OTP mới thử bằng số điện thoại thử nghiệm của Firebase, chưa nhận SMS thật trên
  điện thoại.
- Ảnh lưu base64 trong Firestore nên phải nén nhỏ, chất lượng ảnh bị giảm.
- Yêu thích và xem gần đây chỉ lưu trên một máy, đổi điện thoại thì mất.
- Lịch sử đặt giá của tôi cần tạo thêm index trên Firestore.
- Không có Cloud Functions nên phiên chỉ được đóng khi có người mở app sau giờ kết thúc.
- Thời gian còn lại tính theo đồng hồ của điện thoại, máy sai giờ thì đếm ngược sai (server
  vẫn chặn đặt giá sau giờ kết thúc).
- Rules chưa buộc mỗi lần tăng giá phải kèm đúng một dòng trong lịch sử: người gọi thẳng
  Firestore, không qua app, có thể tăng giá mà lịch sử không ghi lại.

### 3.3. Hướng phát triển

- Thông báo đẩy (FCM) khi bị vượt giá hoặc khi thắng phiên.
- Đồng bộ danh sách yêu thích lên Firestore để dùng trên nhiều máy.
- Dùng Firebase Storage cho ảnh chất lượng cao.
- Thanh toán và đánh giá người bán sau khi phiên kết thúc.
