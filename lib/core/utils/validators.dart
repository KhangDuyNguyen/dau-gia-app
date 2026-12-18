/// Các hàm kiểm tra dữ liệu nhập ở form đăng ký/đăng nhập.
/// Mỗi hàm trả về `null` nếu hợp lệ, hoặc câu báo lỗi tiếng Việt
/// (đúng kiểu `validator` của TextFormField).
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w.+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$',
  );

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Vui lòng nhập email';
    if (!_emailRegex.hasMatch(v)) return 'Email không đúng định dạng';
    return null;
  }

  /// Mật khẩu tối thiểu 8 ký tự.
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (v.length < 8) return 'Mật khẩu phải có ít nhất 8 ký tự';
    return null;
  }

  /// Ở màn hình đăng nhập chỉ cần kiểm tra không để trống.
  static String? passwordRequired(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập lại mật khẩu';
    if (value != password) return 'Mật khẩu nhập lại không khớp';
    return null;
  }

  static String? displayName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Vui lòng nhập họ tên';
    if (v.length < 2) return 'Họ tên quá ngắn';
    if (v.length > 50) return 'Họ tên tối đa 50 ký tự';
    return null;
  }

  /// Chuẩn hóa số điện thoại Việt Nam sang dạng quốc tế `+84...`.
  /// Trả về `null` nếu không hợp lệ.
  ///   0912345678   -> +84912345678
  ///   84912345678  -> +84912345678
  ///   +84912345678 -> +84912345678
  /// Số quốc tế khác (+1, +44, ...) được giữ nguyên để dùng được số điện thoại
  /// test khai báo trong Firebase, vd. +1 650-555-3434 -> +16505553434.
  static String? normalizePhone(String? input) {
    var v = (input ?? '').replaceAll(RegExp(r'[\s\-.()]'), '');
    if (v.startsWith('+') && !v.startsWith('+84')) {
      return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(v) ? v : null;
    }
    if (v.startsWith('+84')) {
      v = v.substring(3);
    } else if (v.startsWith('84')) {
      v = v.substring(2);
    } else if (v.startsWith('0')) {
      v = v.substring(1);
    } else {
      return null;
    }
    // Số di động VN sau mã vùng: 9 chữ số, bắt đầu bằng 3, 5, 7, 8 hoặc 9.
    if (!RegExp(r'^[35789]\d{8}$').hasMatch(v)) return null;
    return '+84$v';
  }

  static String? phone(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Vui lòng nhập số điện thoại';
    if (normalizePhone(value) == null) return 'Số điện thoại không hợp lệ';
    return null;
  }

  /// Mã OTP gồm đúng 6 chữ số.
  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Vui lòng nhập mã OTP';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Mã OTP gồm 6 chữ số';
    return null;
  }
}
