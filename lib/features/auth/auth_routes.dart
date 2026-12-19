import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/otp_verify_screen.dart';
import 'screens/phone_login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/verify_email_screen.dart';

/// Các đường dẫn thuộc module auth (dùng cho redirect khi chưa đăng nhập).
const authPaths = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.phoneLogin,
  AppRoutes.otpVerify,
  AppRoutes.forgotPassword,
  AppRoutes.verifyEmail,
};

final List<RouteBase> authRoutes = [
  GoRoute(
    path: AppRoutes.splash,
    builder: (context, state) => const SplashScreen(),
  ),
  GoRoute(
    path: AppRoutes.login,
    builder: (context, state) => const LoginScreen(),
  ),
  GoRoute(
    path: AppRoutes.register,
    builder: (context, state) => const RegisterScreen(),
  ),
  GoRoute(
    path: AppRoutes.phoneLogin,
    builder: (context, state) => const PhoneLoginScreen(),
  ),
  GoRoute(
    path: AppRoutes.otpVerify,
    // extra: verificationId (String) truyền từ PhoneLoginScreen.
    builder: (context, state) =>
        OtpVerifyScreen(verificationId: state.extra as String?),
  ),
  GoRoute(
    path: AppRoutes.forgotPassword,
    builder: (context, state) => const ForgotPasswordScreen(),
  ),
  GoRoute(
    path: AppRoutes.verifyEmail,
    builder: (context, state) => const VerifyEmailScreen(),
  ),
];
