import 'package:firebase_auth/firebase_auth.dart';

/// Hợp đồng cho phần xác thực. Phụ trách: Khang (feature/khang-auth).
///
/// Màn hình và provider chỉ gọi qua interface này, không gọi FirebaseAuth
/// trực tiếp, để các bạn khác code song song được.
abstract class AuthService {
  /// Người dùng Firebase hiện tại (null nếu chưa đăng nhập).
  User? get currentUser;

  /// Phát ra mỗi khi đăng nhập/đăng xuất.
  Stream<User?> authStateChanges();

  /// Đăng ký bằng email + mật khẩu, tạo document `users/{uid}`
  /// và gửi email xác minh.
  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  /// Gửi lại link xác minh tới email của người dùng hiện tại.
  Future<void> sendEmailVerification();

  /// Tải lại user và trả về true nếu email đã được xác minh.
  Future<bool> reloadAndCheckEmailVerified();

  Future<void> sendPasswordResetEmail(String email);

  /// Gửi mã OTP tới [phoneNumber] (định dạng +84...).
  /// [onCodeSent] trả về verificationId để dùng ở [verifyOtp].
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
    void Function()? onAutoVerified,
    int? resendToken,
  });

  /// Đăng nhập (hoặc tạo tài khoản) bằng mã OTP người dùng nhập.
  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<void> signOut();
}

/// Chế độ demo OTP: chỉ dùng số điện thoại test khai báo trong Firebase Console
/// (Authentication > Sign-in method > Phone > Phone numbers for testing), bỏ qua
/// bước kiểm tra app (Play Integrity / reCAPTCHA) nên chạy được trên máy ảo.
/// Bật bằng: `flutter run --dart-define=PHONE_TEST_MODE=true`.
/// Khi bật, số điện thoại thật KHÔNG nhận được SMS.
const bool kPhoneTestMode = bool.fromEnvironment('PHONE_TEST_MODE');

/// Lỗi xác thực đã được dịch sang tiếng Việt để hiển thị cho người dùng.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}
