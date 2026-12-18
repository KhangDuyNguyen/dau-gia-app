import '../../core/routes/app_routes.dart';
import 'auth_routes.dart';

/// AuthGate: chọn màn hình theo trạng thái đăng nhập. Router gọi hàm này mỗi
/// khi [AuthProvider] thay đổi. Trả về đường dẫn cần chuyển tới, hoặc `null`
/// nếu được ở lại [location].
///
///   chưa biết trạng thái  -> Splash (chờ Firebase khôi phục phiên)
///   chưa đăng nhập        -> Login (vẫn vào được Đăng ký, OTP, Quên mật khẩu)
///   chưa xác minh email   -> màn chờ xác minh
///   đã xác minh / SĐT     -> Home
String? authGateRedirect({
  required bool initialized,
  required bool loggedIn,
  required bool needsEmailVerification,
  required String location,
}) {
  if (!initialized) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }

  final onAuthPage = authPaths.contains(location);

  if (!loggedIn) {
    if (onAuthPage && location != AppRoutes.verifyEmail) return null;
    return AppRoutes.login;
  }

  if (needsEmailVerification) {
    return location == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail;
  }

  if (onAuthPage || location == AppRoutes.splash) return AppRoutes.home;
  return null;
}
