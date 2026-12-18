import 'package:dau_gia_app/core/routes/app_routes.dart';
import 'package:dau_gia_app/features/auth/auth_gate.dart';
import 'package:flutter_test/flutter_test.dart';

String? go(
  String location, {
  bool initialized = true,
  bool loggedIn = false,
  bool needsVerify = false,
}) {
  return authGateRedirect(
    initialized: initialized,
    loggedIn: loggedIn,
    needsEmailVerification: needsVerify,
    location: location,
  );
}

void main() {
  group('authGateRedirect', () {
    test('chưa biết trạng thái đăng nhập -> ở màn chờ', () {
      expect(go(AppRoutes.splash, initialized: false), isNull);
      expect(go(AppRoutes.home, initialized: false), AppRoutes.splash);
      expect(go(AppRoutes.login, initialized: false), AppRoutes.splash);
    });

    test('chưa đăng nhập -> Login, nhưng vẫn vào được các trang auth', () {
      expect(go(AppRoutes.splash), AppRoutes.login);
      expect(go(AppRoutes.home), AppRoutes.login);
      expect(go(AppRoutes.auctionDetailPath('a1')), AppRoutes.login);
      expect(go(AppRoutes.verifyEmail), AppRoutes.login);
      expect(go(AppRoutes.login), isNull);
      expect(go(AppRoutes.register), isNull);
      expect(go(AppRoutes.phoneLogin), isNull);
      expect(go(AppRoutes.otpVerify), isNull);
      expect(go(AppRoutes.forgotPassword), isNull);
    });

    test(
      'đã đăng nhập nhưng chưa xác minh email -> chỉ ở màn chờ xác minh',
      () {
        for (final loc in [
          AppRoutes.splash,
          AppRoutes.login,
          AppRoutes.home,
          AppRoutes.createAuction,
        ]) {
          expect(
            go(loc, loggedIn: true, needsVerify: true),
            AppRoutes.verifyEmail,
          );
        }
        expect(
          go(AppRoutes.verifyEmail, loggedIn: true, needsVerify: true),
          isNull,
        );
      },
    );

    test('đã xác minh -> Home, không quay lại trang auth', () {
      expect(go(AppRoutes.splash, loggedIn: true), AppRoutes.home);
      expect(go(AppRoutes.login, loggedIn: true), AppRoutes.home);
      expect(go(AppRoutes.verifyEmail, loggedIn: true), AppRoutes.home);
      expect(go(AppRoutes.home, loggedIn: true), isNull);
      expect(go(AppRoutes.auctionDetailPath('a1'), loggedIn: true), isNull);
    });
  });
}
