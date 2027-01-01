import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/services/auth_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_auth_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_firebase_auth.dart';

/// Giống lúc quên đăng rules lên Firebase: đọc được, ghi bị từ chối.
class _ReadOnlyFirestore extends FakeFirebaseFirestore {
  @override
  Future<void> maybeThrowSecurityException(String path, Object method) async {
    if ('$method'.endsWith('write')) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
  }
}

Matcher failsWith(String message) =>
    throwsA(isA<AuthFailure>().having((e) => e.message, 'message', message));

void main() {
  late FakeFirebaseAuth auth;
  late FirebaseFirestore db;
  late FirebaseAuthService service;

  void setUpWith(FirebaseFirestore firestore) {
    auth = FakeFirebaseAuth();
    db = firestore;
    service = FirebaseAuthService(auth: auth, db: db);
  }

  setUp(() => setUpWith(FakeFirebaseFirestore()));

  Future<Map<String, dynamic>?> profile(String uid) async =>
      (await db.collection(FirestoreCollections.users).doc(uid).get()).data();

  Future<void> register() => service.registerWithEmail(
    email: ' khang@gmail.com ',
    password: '12345678',
    displayName: ' Duy Khang ',
  );

  group('Đăng ký bằng email', () {
    test('tạo tài khoản, gửi link xác minh và ghi hồ sơ', () async {
      await register();

      expect(auth.calls, [
        'createUser',
        'updateDisplayName',
        'sendEmailVerification',
      ]);
      final data = (await profile('uid-khang@gmail.com'))!;
      expect(data['uid'], 'uid-khang@gmail.com');
      expect(data['displayName'], 'Duy Khang');
      expect(data['email'], 'khang@gmail.com');
      expect(data['createdAt'], isA<Timestamp>());
    });

    test('email đã có người dùng: báo tiếng Việt, không ghi hồ sơ', () async {
      auth.errors['createUser'] = 'email-already-in-use';

      await expectLater(
        register(),
        failsWith(
          'Email này đã được đăng ký. Hãy đăng nhập hoặc dùng email khác.',
        ),
      );
      expect(await profile('uid-khang@gmail.com'), isNull);
    });

    test('Firestore từ chối ghi hồ sơ: vẫn đã gửi link xác minh', () async {
      setUpWith(_ReadOnlyFirestore());

      await expectLater(
        register(),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('chưa lưu được hồ sơ'),
          ),
        ),
      );
      expect(auth.calls, contains('sendEmailVerification'));
    });
  });

  group('Đăng nhập bằng email', () {
    test('tạo bù hồ sơ nếu lúc đăng ký chưa ghi được', () async {
      auth.addAccount('u1', email: 'khang@gmail.com', displayName: 'Khang');

      await service.signInWithEmail(
        email: ' khang@gmail.com ',
        password: '12345678',
      );

      expect((await profile('u1'))!['displayName'], 'Khang');
    });

    test('không ghi đè hồ sơ người dùng đã sửa', () async {
      auth.addAccount('u1', email: 'khang@gmail.com', displayName: 'Khang');
      await db.collection(FirestoreCollections.users).doc('u1').set({
        'displayName': 'Tên đã sửa',
        'address': 'TP.HCM',
      });

      await service.signInWithEmail(
        email: 'khang@gmail.com',
        password: '12345678',
      );

      expect(await profile('u1'), {
        'displayName': 'Tên đã sửa',
        'address': 'TP.HCM',
      });
    });

    test('Firestore lỗi thì vẫn đăng nhập được', () async {
      setUpWith(_ReadOnlyFirestore());
      auth.addAccount('u1', email: 'khang@gmail.com');

      await service.signInWithEmail(
        email: 'khang@gmail.com',
        password: '12345678',
      );

      expect(service.currentUser?.uid, 'u1');
    });

    test('sai mật khẩu: báo tiếng Việt', () async {
      auth.errors['signIn'] = 'invalid-credential';
      await expectLater(
        service.signInWithEmail(email: 'a@b.com', password: 'sai'),
        failsWith('Email hoặc mật khẩu không đúng.'),
      );
    });
  });

  group('Xác minh email', () {
    test('tải lại tài khoản để biết đã bấm link chưa', () async {
      await register();
      expect(await service.reloadAndCheckEmailVerified(), isFalse);

      (auth.currentUser! as FakeAccount).emailVerified = true;
      expect(await service.reloadAndCheckEmailVerified(), isTrue);
      expect(auth.calls.where((c) => c == 'reload'), hasLength(2));
    });

    test('xác minh xong thì có hồ sơ dù lúc đăng ký gửi email lỗi', () async {
      auth.errors['sendEmailVerification'] = 'too-many-requests';
      await expectLater(register(), throwsA(isA<AuthFailure>()));
      expect(await profile('uid-khang@gmail.com'), isNull);

      // Bấm "Gửi lại email", mở link, app tự vào Trang chủ: người dùng không
      // đăng nhập lại nên đây là lần cuối app có dịp tạo hồ sơ.
      (auth.currentUser! as FakeAccount).emailVerified = true;
      await service.reloadAndCheckEmailVerified();

      final data = await profile('uid-khang@gmail.com');
      expect(data?['displayName'], 'Duy Khang');
      expect(data?['email'], 'khang@gmail.com');
    });
  });

  group('Quên mật khẩu', () {
    test('gửi link tới email đã bỏ khoảng trắng', () async {
      await service.sendPasswordResetEmail(' khang@gmail.com ');
      expect(auth.calls, ['resetPassword:khang@gmail.com']);
    });

    test('email chưa đăng ký: không báo sai mật khẩu', () async {
      auth.errors['resetPassword:la@gmail.com'] = 'user-not-found';
      // Màn hình đã ghi "nếu email này đã đăng ký", nên coi như gửi xong.
      await service.sendPasswordResetEmail('la@gmail.com');
    });
  });

  group('Đăng nhập bằng OTP', () {
    const phone = '+84900000001';

    Future<({List<String> sent, List<String> errors, int auto})>
    sendOtp() async {
      final sent = <String>[];
      final errors = <String>[];
      var auto = 0;
      await service.sendOtp(
        phoneNumber: phone,
        onCodeSent: (id, _) => sent.add(id),
        onError: errors.add,
        onAutoVerified: () => auto++,
      );
      await pumpEventQueue();
      return (sent: sent, errors: errors, auto: auto);
    }

    test('nhập đúng mã: đăng nhập, tạo hồ sơ, tên không lộ số', () async {
      final result = await sendOtp();
      expect(result.sent, [phone]);

      await service.verifyOtp(verificationId: phone, smsCode: ' 123456 ');

      final data = (await profile(phone))!;
      expect(data['phoneNumber'], phone);
      expect(data['displayName'], 'Người dùng 001');
    });

    test('nhập sai mã: báo tiếng Việt, chưa đăng nhập', () async {
      await expectLater(
        service.verifyOtp(verificationId: phone, smsCode: '000000'),
        failsWith('Mã OTP không đúng.'),
      );
      expect(service.currentUser, isNull);
    });

    test('Android tự đọc SMS: đăng nhập luôn và có hồ sơ', () async {
      auth.autoVerify = true;
      final result = await sendOtp();

      expect(result.auto, 1);
      expect(result.sent, isEmpty);
      expect((await profile(phone))!['displayName'], 'Người dùng 001');
    });

    test('Firebase không gửi được mã: báo tiếng Việt', () async {
      auth.errors['sendOtp'] = 'quota-exceeded';
      final result = await sendOtp();
      expect(result.errors.single, contains('Đã hết lượt gửi SMS'));
    });
  });
}
