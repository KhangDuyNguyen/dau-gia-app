import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/core/widgets/home_shell.dart';
import 'package:dau_gia_app/features/auth/screens/forgot_password_screen.dart';
import 'package:dau_gia_app/features/auth/screens/login_screen.dart';
import 'package:dau_gia_app/features/auth/screens/otp_verify_screen.dart';
import 'package:dau_gia_app/features/auth/screens/phone_login_screen.dart';
import 'package:dau_gia_app/features/auth/screens/register_screen.dart';
import 'package:dau_gia_app/features/auth/screens/verify_email_screen.dart';
import 'package:dau_gia_app/services/auth_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';
import 'support/test_phone.dart';

/// Đi qua các màn hình auth bằng router thật của app, như người dùng bấm.
void main() {
  late FakeAuthService auth;

  /// Đủ lâu cho hiệu ứng chuyển trang. Không dùng pumpAndSettle vì màn OTP và
  /// màn chờ xác minh có đồng hồ chạy liên tục.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> openApp(
    WidgetTester tester, {
    FakeUser? user,
    Map<String, Object> prefs = const {},
  }) async {
    useTallScreen(tester);
    SharedPreferences.setMockInitialValues(prefs);
    auth = FakeAuthService();
    await tester.pumpWidget(
      TestPhone(
        db: FakeFirebaseFirestore(),
        prefs: await SharedPreferences.getInstance(),
        auth: auth,
        user: user,
      ),
    );
    await settle(tester);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  /// Nút chính của màn hình (tiêu đề trang có thể trùng chữ với nút).
  Future<void> submit(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await settle(tester);
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await settle(tester);
  }

  Future<void> fillRegisterForm(
    WidgetTester tester, {
    String confirm = '12345678',
  }) async {
    await tapText(tester, 'Chưa có tài khoản? Đăng ký');
    await tester.enterText(field('Họ và tên'), 'Duy Khang');
    await tester.enterText(field('Email'), 'khang@gmail.com');
    await tester.enterText(field('Mật khẩu (ít nhất 8 ký tự)'), '12345678');
    await tester.enterText(field('Nhập lại mật khẩu'), confirm);
    await submit(tester, 'Đăng ký');
  }

  Future<void> requestOtp(WidgetTester tester, String phone) async {
    await tapText(tester, 'Đăng nhập bằng số điện thoại (OTP)');
    await tester.enterText(find.byType(TextFormField), phone);
    await submit(tester, 'Gửi mã OTP');
  }

  group('Đăng nhập', () {
    testWidgets('đúng mật khẩu thì vào Trang chủ', (tester) async {
      await openApp(tester);
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(field('Email'), 'khang@gmail.com');
      await tester.enterText(field('Mật khẩu'), '12345678');
      await submit(tester, 'Đăng nhập');

      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('bỏ trống thì báo lỗi từng ô', (tester) async {
      await openApp(tester);
      await submit(tester, 'Đăng nhập');

      expect(find.text('Vui lòng nhập email'), findsOneWidget);
      expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('sai mật khẩu thì báo lỗi và ở lại', (tester) async {
      await openApp(tester);
      auth.signInError = const AuthFailure('Email hoặc mật khẩu không đúng.');
      await tester.enterText(field('Email'), 'khang@gmail.com');
      await tester.enterText(field('Mật khẩu'), 'sai-mat-khau');
      await submit(tester, 'Đăng nhập');

      expect(find.text('Email hoặc mật khẩu không đúng.'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('mở lại app: còn phiên cũ thì vào thẳng Trang chủ', (
      tester,
    ) async {
      final user = FakeUser(email: 'khang@gmail.com', emailVerified: true);
      await openApp(tester, user: user);
      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('mở lại app: đã bỏ "Ghi nhớ đăng nhập" thì phải đăng nhập', (
      tester,
    ) async {
      await openApp(
        tester,
        user: FakeUser(email: 'khang@gmail.com', emailVerified: true),
        prefs: {
          PrefKeys.rememberMe: false,
          PrefKeys.lastEmail: 'khang@gmail.com',
        },
      );

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('khang@gmail.com'), findsOneWidget); // điền sẵn
    });

    testWidgets('đăng xuất ở Hồ sơ thì về màn Đăng nhập', (tester) async {
      final user = FakeUser(email: 'khang@gmail.com', emailVerified: true);
      await openApp(tester, user: user);
      await tapText(tester, 'Hồ sơ');
      await tapText(tester, 'Đăng xuất');
      await submit(tester, 'Đăng xuất'); // hộp thoại xác nhận

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
    });
  });

  group('Đăng ký và xác minh email', () {
    testWidgets('đăng ký, chờ xác minh, bấm link thì tự vào Trang chủ', (
      tester,
    ) async {
      await openApp(tester);
      await fillRegisterForm(tester);

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.textContaining('khang@gmail.com'), findsOneWidget);

      await submit(tester, 'Tôi đã xác minh');
      expect(find.textContaining('Email chưa được xác minh'), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);

      auth.openVerificationLink();
      await tester.pump(const Duration(seconds: 4)); // app tự kiểm tra ngầm
      await settle(tester);
      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('bấm "Tôi đã xác minh" sớm quá: lời nhắc không theo vào app', (
      tester,
    ) async {
      await openApp(tester, user: FakeUser(email: 'khang@gmail.com'));
      await submit(tester, 'Tôi đã xác minh');
      expect(find.textContaining('Email chưa được xác minh'), findsOneWidget);

      auth.openVerificationLink();
      await submit(tester, 'Tôi đã xác minh');
      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.textContaining('Email chưa được xác minh'), findsNothing);
    });

    testWidgets('nhập lại mật khẩu không khớp thì không gửi đi', (
      tester,
    ) async {
      await openApp(tester);
      await fillRegisterForm(tester, confirm: '87654321');

      expect(find.text('Mật khẩu nhập lại không khớp'), findsOneWidget);
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(auth.currentUser, isNull);
    });

    testWidgets('gửi lại email thì khóa nút 60 giây', (tester) async {
      await openApp(tester, user: FakeUser(email: 'khang@gmail.com'));
      await tapText(tester, 'Gửi lại email xác minh');

      expect(auth.verificationEmails, 1);
      final waiting = find.textContaining('Gửi lại email (');
      await tester.tap(waiting);
      expect(auth.verificationEmails, 1);

      await tester.pump(const Duration(seconds: 60));
      await tapText(tester, 'Gửi lại email xác minh');
      expect(auth.verificationEmails, 2);
    });

    testWidgets('lỗi ở màn Đăng ký không theo về màn Đăng nhập', (
      tester,
    ) async {
      await openApp(tester);
      auth.registerError = const AuthFailure('Email này đã được đăng ký.');
      await fillRegisterForm(tester);
      expect(find.text('Email này đã được đăng ký.'), findsOneWidget);

      await goBack(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Email này đã được đăng ký.'), findsNothing);
    });
  });

  group('Quên mật khẩu', () {
    Future<void> requestReset(WidgetTester tester) async {
      await openApp(tester);
      await tapText(tester, 'Quên mật khẩu?');
      await tester.enterText(field('Email'), 'khang@gmail.com');
      await submit(tester, 'Gửi link đặt lại');
    }

    testWidgets('gửi link rồi báo đã gửi', (tester) async {
      await requestReset(tester);

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(auth.resetEmails, ['khang@gmail.com']);
      expect(find.textContaining('Đã gửi email đặt lại'), findsOneWidget);
    });

    testWidgets('gửi lại bị lỗi thì không còn báo đã gửi', (tester) async {
      await requestReset(tester);
      auth.resetError = const AuthFailure('Bạn thao tác quá nhiều lần.');
      await submit(tester, 'Gửi lại');

      expect(find.text('Bạn thao tác quá nhiều lần.'), findsOneWidget);
      expect(find.textContaining('Đã gửi email đặt lại'), findsNothing);
    });
  });

  group('Đăng nhập bằng OTP', () {
    testWidgets('sai mã thì báo lỗi, đúng mã thì vào Trang chủ', (
      tester,
    ) async {
      await openApp(tester);
      await requestOtp(tester, '0900000001');

      expect(find.byType(OtpVerifyScreen), findsOneWidget);
      expect(find.textContaining('+84900000001'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '000000');
      await submit(tester, 'Xác nhận');
      expect(find.text('Mã OTP không đúng.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField),
        FakeAuthService.otpCode,
      );
      await submit(tester, 'Xác nhận');
      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('gửi lại mã sau 60 giây', (tester) async {
      await openApp(tester);
      await requestOtp(tester, '0900000001');
      expect(find.text('Gửi lại mã'), findsNothing);

      await tester.pump(const Duration(seconds: 60));
      await tapText(tester, 'Gửi lại mã');

      expect(auth.otpRequests, [
        (phone: '+84900000001', resendToken: null),
        (phone: '+84900000001', resendToken: 7),
      ]);
      expect(find.text('Đã gửi lại mã OTP.'), findsOneWidget);
    });

    testWidgets('số điện thoại sai thì không gửi mã', (tester) async {
      await openApp(tester);
      await requestOtp(tester, '12345');

      expect(find.text('Số điện thoại không hợp lệ'), findsOneWidget);
      expect(auth.otpRequests, isEmpty);
    });

    testWidgets('lỗi mã OTP không theo về các màn trước', (tester) async {
      await openApp(tester);
      await requestOtp(tester, '0900000001');
      await tester.enterText(find.byType(TextFormField), '000000');
      await submit(tester, 'Xác nhận');
      expect(find.text('Mã OTP không đúng.'), findsOneWidget);

      await goBack(tester);
      expect(find.byType(PhoneLoginScreen), findsOneWidget);
      expect(find.text('Mã OTP không đúng.'), findsNothing);

      await goBack(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Mã OTP không đúng.'), findsNothing);
    });
  });

  group('Nhập sai rồi sửa lại đúng thì chữ báo lỗi mất ngay', () {
    Future<void> fix(
      WidgetTester tester,
      Finder input,
      String valid, {
      required String error,
    }) async {
      expect(find.text(error), findsOneWidget);
      await tester.enterText(input, valid);
      await settle(tester);
      expect(find.text(error), findsNothing);
    }

    testWidgets('màn Đăng nhập', (tester) async {
      await openApp(tester);
      await tester.enterText(field('Email'), 'khang');
      await submit(tester, 'Đăng nhập');

      await fix(
        tester,
        field('Email'),
        'khang@gmail.com',
        error: 'Email không đúng định dạng',
      );
      // Ô chưa sửa thì vẫn nhắc.
      expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
    });

    testWidgets('màn Đăng ký', (tester) async {
      await openApp(tester);
      await fillRegisterForm(tester, confirm: '87654321');

      await fix(
        tester,
        field('Nhập lại mật khẩu'),
        '12345678',
        error: 'Mật khẩu nhập lại không khớp',
      );
    });

    testWidgets('màn Quên mật khẩu', (tester) async {
      await openApp(tester);
      await tapText(tester, 'Quên mật khẩu?');
      await submit(tester, 'Gửi link đặt lại');

      await fix(
        tester,
        field('Email'),
        'khang@gmail.com',
        error: 'Vui lòng nhập email',
      );
    });

    testWidgets('màn Nhập số điện thoại', (tester) async {
      await openApp(tester);
      await requestOtp(tester, '12345');

      await fix(
        tester,
        find.byType(TextFormField),
        '0900000001',
        error: 'Số điện thoại không hợp lệ',
      );
    });

    testWidgets('màn Nhập mã OTP', (tester) async {
      await openApp(tester);
      await requestOtp(tester, '0900000001');
      await tester.enterText(find.byType(TextFormField), '12');
      await submit(tester, 'Xác nhận');

      await fix(
        tester,
        find.byType(TextFormField),
        FakeAuthService.otpCode,
        error: 'Mã OTP gồm 6 chữ số',
      );
    });
  });
}
