import 'package:dau_gia_app/core/utils/public_name.dart';
import 'package:dau_gia_app/services/firebase/firebase_auth_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_user_service.dart';
import 'package:dau_gia_app/services/user_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';

class _OfflineUserService implements UserService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw Exception('mất mạng');
}

class _FakeCredential implements UserCredential {
  _FakeCredential(this.user);
  @override
  final User? user;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// FirebaseAuth giả: mọi mã OTP đều đúng, đăng nhập thành [_user].
class _FakeFirebaseAuth implements FirebaseAuth {
  _FakeFirebaseAuth(this._user);
  final User _user;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async =>
      _FakeCredential(_user);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeFirebaseFirestore db;
  late UserService users;

  setUp(() {
    db = FakeFirebaseFirestore();
    users = FirestoreUserService(db: db);
  });

  group('publicNameOf', () {
    test('ưu tiên tên trong hồ sơ vì màn Sửa hồ sơ chỉ ghi vào đó', () async {
      await db.collection('users').doc('u1').set({'displayName': ' Tên mới '});
      final user = FakeUser(displayName: 'Tên cũ');
      expect(await publicNameOf(user, users), 'Tên mới');
    });

    test('không đọc được hồ sơ thì dùng tên tài khoản', () async {
      final user = FakeUser(displayName: 'Khang');
      expect(await publicNameOf(user, _OfflineUserService()), 'Khang');
    });

    test('không có tên thì không để lộ nguyên email hay SĐT', () async {
      expect(
        await publicNameOf(FakeUser(email: 'khang@gmail.com'), users),
        'khang',
      );
      expect(
        await publicNameOf(FakeUser(phoneNumber: '+84900000001'), users),
        'Người dùng 001',
      );
      expect(await publicNameOf(FakeUser(), users), 'Người dùng mới');
    });
  });

  test('đăng nhập OTP lần đầu: tên hồ sơ không phải số điện thoại', () async {
    final auth = FirebaseAuthService(
      auth: _FakeFirebaseAuth(FakeUser(uid: 'p1', phoneNumber: '+84900000001')),
      db: db,
    );

    await auth.verifyOtp(verificationId: 'v1', smsCode: '123456');

    final profile = await users.getUser('p1');
    expect(profile?.displayName, 'Người dùng 001');
    expect(profile?.phoneNumber, '+84900000001');
  });
}
