import '../models/user_model.dart';

/// Hợp đồng cho hồ sơ người dùng (`users/{uid}`). Phụ trách: Hoàng
/// (feature/hoang-profile). Tách riêng khỏi AuthService để hai người không
/// sửa chung một file.
abstract class UserService {
  Future<UserModel?> getUser(String uid);

  /// Theo dõi hồ sơ realtime (màn hình hồ sơ tự cập nhật khi sửa).
  Stream<UserModel?> watchUser(String uid);

  /// Tạo mới hoặc ghi đè hồ sơ (dùng khi đăng ký / đăng nhập OTP lần đầu).
  Future<void> createOrUpdateUser(UserModel user);

  /// Cập nhật một số trường (displayName, phoneNumber, address, avatar...).
  Future<void> updateUser(String uid, Map<String, dynamic> fields);
}
