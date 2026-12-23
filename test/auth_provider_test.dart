import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/providers/auth_provider.dart';
import 'package:dau_gia_app/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(FakeAuthService, AuthProvider)> build(
    Map<String, Object> prefsValues,
  ) async {
    SharedPreferences.setMockInitialValues(prefsValues);
    final prefs = await SharedPreferences.getInstance();
    final service = FakeAuthService();
    final provider = AuthProvider(service, prefs);
    return (service, provider);
  }

  group('Ghi nhớ đăng nhập (shared_preferences)', () {
    test('mặc định ghi nhớ: phiên cũ được giữ lại', () async {
      final (service, auth) = await build({});
      expect(auth.rememberMe, isTrue);
      expect(auth.initialized, isFalse);

      service.emit(FakeUser(email: 'a@b.com', emailVerified: true));
      await settle();

      expect(auth.initialized, isTrue);
      expect(auth.isLoggedIn, isTrue);
      expect(service.signOutCalls, 0);
    });

    test('tắt ghi nhớ: mở app lại thì phiên cũ bị đăng xuất', () async {
      final (service, auth) = await build({PrefKeys.rememberMe: false});

      service.emit(FakeUser(email: 'a@b.com', emailVerified: true));
      await settle();

      expect(service.signOutCalls, 1);
      expect(auth.initialized, isTrue);
      expect(auth.isLoggedIn, isFalse);
    });

    test(
      'tắt ghi nhớ nhưng đăng nhập trong lần chạy này thì không bị đá ra',
      () async {
        final (service, auth) = await build({PrefKeys.rememberMe: false});
        service.emit(null); // lần đầu: chưa đăng nhập
        await settle();

        final ok = await auth.signIn('khang@gmail.com', '12345678');
        await settle();

        expect(ok, isTrue);
        expect(auth.isLoggedIn, isTrue);
        expect(service.signOutCalls, 0);
      },
    );

    test('setRememberMe lưu vào shared_preferences', () async {
      final (_, auth) = await build({});
      await auth.setRememberMe(false);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PrefKeys.rememberMe), isFalse);
      expect(auth.rememberMe, isFalse);
    });

    test('đăng nhập thành công thì nhớ email gần nhất', () async {
      final (service, auth) = await build({});
      service.emit(null);
      await settle();

      await auth.signIn(' khang@gmail.com ', '12345678');
      expect(auth.lastEmail, 'khang@gmail.com');
    });
  });

  group('Người dùng hiện tại', () {
    test('đăng ký xong thì có tên ngay, không cần mở lại app', () async {
      final (service, auth) = await build({});
      service.emit(null);
      await settle();

      await auth.register(
        displayName: 'Duy Khang',
        email: 'khang@gmail.com',
        password: '12345678',
      );
      await settle();

      expect(auth.user?.displayName, 'Duy Khang');
    });
  });

  group('Lỗi và trạng thái', () {
    test('lỗi AuthFailure hiện thông báo tiếng Việt, tắt loading', () async {
      final (service, auth) = await build({});
      service.signInError = const AuthFailure(
        'Email hoặc mật khẩu không đúng.',
      );

      final ok = await auth.signIn('khang@gmail.com', 'sai-mat-khau');

      expect(ok, isFalse);
      expect(auth.errorMessage, 'Email hoặc mật khẩu không đúng.');
      expect(auth.isLoading, isFalse);
      expect(auth.lastEmail, isNull);
    });

    test('tài khoản email chưa xác minh thì phải chờ xác minh', () async {
      final (service, auth) = await build({});
      service.emit(FakeUser(email: 'a@b.com'));
      await settle();
      expect(auth.needsEmailVerification, isTrue);
    });

    test('tài khoản số điện thoại (không có email) không bị chặn', () async {
      final (service, auth) = await build({});
      service.emit(FakeUser());
      await settle();
      expect(auth.needsEmailVerification, isFalse);
    });

    test(
      'kiểm tra ngầm không bật loading và không xóa lỗi đang hiện',
      () async {
        final (service, auth) = await build({});
        final user = FakeUser(email: 'a@b.com');
        service.emit(user);
        await settle();
        service.signInError = const AuthFailure('lỗi cũ');
        await auth.signIn('a@b.com', 'x');

        var loadingSeen = false;
        auth.addListener(() => loadingSeen |= auth.isLoading);
        await auth.refreshEmailVerified();

        expect(loadingSeen, isFalse);
        expect(auth.errorMessage, 'lỗi cũ');

        user.emailVerified = true;
        var notified = false;
        auth.addListener(() => notified = true);
        await auth.refreshEmailVerified();
        expect(notified, isTrue);
        expect(auth.needsEmailVerification, isFalse);
      },
    );
  });
}
