import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/features/profile/screens/change_password_screen.dart';
import 'package:dau_gia_app/features/profile/services/account_service.dart';
import 'package:dau_gia_app/features/profile/services/my_bids_service.dart';
import 'package:dau_gia_app/models/user_model.dart';
import 'package:dau_gia_app/services/firebase/firebase_user_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fake_firebase_auth.dart' show FakeCredential;
import 'support/test_phone.dart';

/// Tài khoản giả có mật khẩu, để test chính FirebaseAccountService.
class _FakeUser implements User {
  _FakeUser({this.email, String provider = 'password'})
    : providerData = [_FakeProvider(provider)];

  String password = 'matkhaucu';

  /// Các hàm đã gọi, theo thứ tự.
  final calls = <String>[];

  /// Mã lỗi ném ra khi gọi updatePassword.
  String? updateError;

  @override
  final String? email;
  @override
  final List<UserInfo> providerData;

  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential credential,
  ) async {
    calls.add('reauthenticate');
    final c = credential as EmailAuthCredential;
    if (c.email != email || c.password != password) {
      throw FirebaseAuthException(code: 'invalid-credential');
    }
    return FakeCredential(this);
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    calls.add('updatePassword');
    if (updateError != null) throw FirebaseAuthException(code: updateError!);
    password = newPassword;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProvider implements UserInfo {
  _FakeProvider(this.providerId);

  @override
  final String providerId;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuth implements FirebaseAuth {
  _FakeAuth(this.currentUser);

  @override
  final User? currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Matcher _failsWith(String message) =>
    throwsA(isA<AccountFailure>().having((e) => e.message, 'message', message));

/// Mở màn Đổi mật khẩu từ một trang trước đó, để kiểm tra nó tự đóng khi xong.
Future<void> _openScreen(WidgetTester tester, _FakeUser user) async {
  useTallScreen(tester);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('Trang trước')),
      ),
      GoRoute(path: '/doi', builder: (_, _) => const ChangePasswordScreen()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<AccountService>.value(
      value: FirebaseAccountService(auth: _FakeAuth(user)),
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  router.push('/doi');
  await tester.pumpAndSettle();
}

Future<void> _submit(
  WidgetTester tester, {
  required String current,
  required String next,
  String? confirm,
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), current);
  await tester.enterText(fields.at(1), next);
  await tester.enterText(fields.at(2), confirm ?? next);
  await tester.tap(find.widgetWithText(FilledButton, 'Đổi mật khẩu'));
  await tester.pumpAndSettle();
}

void main() {
  group('FirebaseAccountService', () {
    test('đúng mật khẩu cũ: xác thực lại rồi mới đổi', () async {
      final user = _FakeUser(email: 'hoang@example.com');
      await FirebaseAccountService(
        auth: _FakeAuth(user),
      ).changePassword(currentPassword: 'matkhaucu', newPassword: 'matkhaumoi');

      expect(user.calls, ['reauthenticate', 'updatePassword']);
      expect(user.password, 'matkhaumoi');
    });

    test('sai mật khẩu cũ: báo lỗi, không đổi', () async {
      final user = _FakeUser(email: 'hoang@example.com');
      await expectLater(
        FirebaseAccountService(auth: _FakeAuth(user))
            .changePassword(currentPassword: 'sai', newPassword: 'matkhaumoi'),
        _failsWith('Mật khẩu hiện tại không đúng.'),
      );
      expect(user.calls, ['reauthenticate']);
      expect(user.password, 'matkhaucu');
    });

    test('Firebase từ chối mật khẩu mới thì báo bằng tiếng Việt', () async {
      final user = _FakeUser(email: 'hoang@example.com')
        ..updateError = 'weak-password';
      await expectLater(
        FirebaseAccountService(auth: _FakeAuth(user)).changePassword(
          currentPassword: 'matkhaucu',
          newPassword: 'matkhaumoi',
        ),
        _failsWith('Mật khẩu mới quá yếu.'),
      );
    });

    test('tài khoản OTP hoặc chưa đăng nhập thì không đổi được', () async {
      for (final user in [_FakeUser(provider: 'phone'), null]) {
        final service = FirebaseAccountService(auth: _FakeAuth(user));
        expect(service.canChangePassword, isFalse);
        await expectLater(
          service.changePassword(currentPassword: 'a', newPassword: 'b'),
          throwsA(isA<AccountFailure>()),
        );
        expect(user?.calls ?? const [], isEmpty);
      }
    });
  });

  group('Màn Đổi mật khẩu', () {
    testWidgets('sai mật khẩu cũ thì ở lại và hiện lỗi, nhập đúng thì xong', (
      tester,
    ) async {
      final user = _FakeUser(email: 'hoang@example.com');
      await _openScreen(tester, user);

      await _submit(tester, current: 'nhamroi1', next: 'matkhaumoi');
      expect(find.text('Mật khẩu hiện tại không đúng.'), findsOneWidget);
      expect(find.byType(ChangePasswordScreen), findsOneWidget);
      expect(user.password, 'matkhaucu');

      await _submit(tester, current: 'matkhaucu', next: 'matkhaumoi');
      expect(user.password, 'matkhaumoi');
      expect(find.text('Đã đổi mật khẩu'), findsOneWidget);
      expect(find.byType(ChangePasswordScreen), findsNothing);
    });

    testWidgets('nhập lại không khớp thì không gọi Firebase', (tester) async {
      final user = _FakeUser(email: 'hoang@example.com');
      await _openScreen(tester, user);
      await _submit(
        tester,
        current: 'matkhaucu',
        next: 'matkhaumoi',
        confirm: 'matkhaukhac',
      );
      expect(user.calls, isEmpty);
    });

    testWidgets('tài khoản OTP chỉ thấy thông báo, không có form', (
      tester,
    ) async {
      await _openScreen(tester, _FakeUser(provider: 'phone'));
      expect(find.textContaining('không có mật khẩu'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    });
  });

  group('FirestoreUserService', () {
    test('ghi hồ sơ rồi đọc lại; sửa một trường thì giữ trường khác', () async {
      final service = FirestoreUserService(db: FakeFirebaseFirestore());
      expect(await service.getUser('me'), isNull);

      await service.createOrUpdateUser(
        const UserModel(
          uid: 'me',
          displayName: 'Hoàng',
          email: 'hoang@example.com',
        ),
      );
      await service.updateUser('me', {'phoneNumber': '+84912345678'});

      final user = (await service.getUser('me'))!;
      expect(user.displayName, 'Hoàng');
      expect(user.email, 'hoang@example.com');
      expect(user.phoneNumber, '+84912345678');
      expect(user.updatedAt, isNotNull);
    });

    test('watchUser tự phát lại khi hồ sơ đổi (realtime)', () async {
      final service = FirestoreUserService(db: FakeFirebaseFirestore());
      await service.updateUser('me', {'displayName': 'Tên cũ'});
      final names = service.watchUser('me').map((u) => u?.displayName);
      final done = expectLater(names, emitsInOrder(['Tên cũ', 'Tên mới']));
      await pumpEventQueue();
      await service.updateUser('me', {'displayName': 'Tên mới'});
      await done;
    });

    test('tài khoản cũ chưa có hồ sơ vẫn sửa được', () async {
      final service = FirestoreUserService(db: FakeFirebaseFirestore());
      await service.updateUser('cu', {'displayName': 'Hoàng'});
      expect((await service.getUser('cu'))!.displayName, 'Hoàng');
    });
  });

  test('lịch sử đặt giá: chỉ lấy lượt của mình, gom theo từng phiên', () async {
    final db = FakeFirebaseFirestore();
    Future<void> bid(String auction, String uid, int amount, int minute) => db
        .collection(FirestoreCollections.auctions)
        .doc(auction)
        .collection(FirestoreCollections.bids)
        .add({
          'auctionId': auction,
          'bidderId': uid,
          'bidderName': uid,
          'amount': amount,
          'createdAt': DateTime(2026, 12, 29, 8, minute),
        });
    await bid('dongho', 'me', 110000, 1);
    await bid('dongho', 'nguoikhac', 120000, 2);
    await bid('dongho', 'me', 130000, 3);
    await bid('tainghe', 'me', 50000, 4);
    await bid('banphim', 'nguoikhac', 90000, 5);

    final mine = await FirestoreMyBidsService(db: db).watchMyBids('me').first;

    expect(mine.map((s) => s.auctionId), ['tainghe', 'dongho']);
    expect(mine.last.bidCount, 2);
    expect(mine.last.myHighestAmount, 130000);
  });
}
