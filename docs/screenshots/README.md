# Ảnh chụp màn hình

Chụp trên máy ảo Android (nút chụp ở thanh công cụ máy ảo, hoặc
`adb exec-out screencap -p > docs\screenshots\<ten>.png`). Đặt đúng tên dưới đây để
bản nháp báo cáo (`docs/BAO_CAO_NHAP.md`) hiện ảnh.

## Module auth (Khang)

| Tên file | Màn hình cần chụp |
|---|---|
| `auth_01_dang_ky.png` | Form Đăng ký đã điền |
| `auth_02_dang_ky_loi.png` | Form Đăng ký bỏ trống sau khi bấm Đăng ký, hiện lỗi đỏ |
| `auth_03_cho_xac_minh.png` | Màn Xác minh email, thấy địa chỉ email |
| `auth_04_email_xac_minh.png` | Email xác minh trong hộp thư (che địa chỉ email thật) |
| `auth_05_nhap_sdt.png` | Màn Đăng nhập bằng SĐT đã nhập số thử nghiệm |
| `auth_06_nhap_otp.png` | Màn Nhập mã OTP |
| `auth_07_dang_nhap.png` | Màn Đăng nhập |
| `auth_08_sai_mat_khau.png` | Màn Đăng nhập báo sai mật khẩu |
| `auth_09_quen_mat_khau.png` | Màn Quên mật khẩu sau khi gửi link |
| `auth_10_email_dat_lai.png` | Email đặt lại mật khẩu trong hộp thư (che địa chỉ email thật) |

Ảnh `auth_*` chụp ngày 02/01/2027 trên máy ảo Android 16, nối với Firebase thật; địa chỉ email,
mã và khóa trong link đã che. Riêng `auth_01` và `auth_08` chụp ngày 01/01/2027 trên trình duyệt
với trình giả lập Firebase.

## Module auction (Đạt)

| Tên file | Màn hình cần chụp |
|---|---|
| `auction_01_dang_san_pham.png` | Form Đăng sản phẩm đã điền, có ảnh |
| `auction_02_bao_loi.png` | Form bỏ trống sau khi bấm Đăng, hiện lỗi đỏ |
| `auction_03_danh_sach.png` | Tab Đấu giá: lưới thẻ + chip danh mục |
| `auction_04_tim_kiem.png` | Tìm "dong ho", có kết quả |
| `auction_05_khoang_gia.png` | Hộp thoại Khoảng giá đã nhập Từ/Đến |
| `auction_06_chi_tiet.png` | Chi tiết phiên, có giá và phần đặt giá |
| `auction_07_menu_chu_phien.png` | Menu ⋮ của chủ phiên: Sửa / Hủy / Xóa |

## Module profile (Hoàng)

| Tên file | Màn hình cần chụp |
|---|---|
| `profile_01_ho_so.png` | Tab Hồ sơ: ảnh đại diện, tên, email, SĐT, menu |
| `profile_02_sua_ho_so.png` | Sửa hồ sơ: form đã điền + ảnh đại diện mới |
| `profile_03_chon_anh.png` | Bảng chọn ảnh (thư viện / chụp / URL / xóa) |
| `profile_04_doi_mat_khau.png` | Đổi mật khẩu, có báo lỗi "Mật khẩu hiện tại không đúng" |
| `profile_05_phien_cua_toi.png` | Phiên đấu giá của tôi, chip lọc trạng thái |
| `profile_06_lich_su_dat_gia.png` | Lịch sử đặt giá: có cả "Đang dẫn đầu" và "Bị vượt giá" |
| `profile_07_lich_su_ket_thuc.png` | Lịch sử đặt giá sau khi phiên kết thúc: "Thắng" / "Thua" |
| `profile_08_nut_tim.png` | Trang chủ: thẻ sản phẩm có nút tim đỏ |
| `profile_09_yeu_thich.png` | Tab Yêu thích |
| `profile_10_xem_gan_day.png` | Tab Xem gần đây |
| `profile_11_cai_dat_sang.png` | Cài đặt, giao diện sáng |
| `profile_12_cai_dat_toi.png` | Cài đặt, giao diện tối |
| `profile_13_dang_xuat.png` | Hộp thoại xác nhận đăng xuất |

Ảnh `profile_*` hiện có chụp ngày 26/12 trên máy ảo với **dữ liệu mẫu** (có dải đỏ "DỮ LIỆU
MẪU" ở góc), chưa phải Firebase thật; cần chụp lại khi có file Firebase. Riêng
`profile_04_doi_mat_khau.png` (29/12) do test tự động vẽ ra từ màn hình thật của app, không
phải chụp trên máy ảo. Còn thiếu toàn bộ ảnh của module auction.
