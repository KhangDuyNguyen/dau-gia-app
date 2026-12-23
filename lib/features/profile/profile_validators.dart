import '../../core/utils/validators.dart';

/// Kiểm tra form của module profile (trả về null nếu hợp lệ).
class ProfileValidators {
  ProfileValidators._();

  /// SĐT không bắt buộc, nhưng đã nhập thì phải đúng định dạng.
  static String? optionalPhone(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    return Validators.normalizePhone(value) == null
        ? 'Số điện thoại không hợp lệ'
        : null;
  }

  static String? address(String? value) {
    if ((value ?? '').trim().length > 200) return 'Địa chỉ tối đa 200 ký tự';
    return null;
  }

  static String? avatarUrl(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Vui lòng nhập đường dẫn ảnh';
    final uri = Uri.tryParse(v);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return 'Đường dẫn phải bắt đầu bằng http:// hoặc https://';
    }
    return null;
  }

  /// Mật khẩu mới: ít nhất 8 ký tự và khác mật khẩu hiện tại.
  static String? newPassword(String? value, String currentPassword) {
    final base = Validators.password(value);
    if (base != null) return base;
    if (value == currentPassword) {
      return 'Mật khẩu mới phải khác mật khẩu hiện tại';
    }
    return null;
  }
}
