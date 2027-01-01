import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// FirebaseAuth giả trong bộ nhớ, đủ những hàm FirebaseAuthService gọi. Khác
/// [FakeAuthService]: dùng để test chính FirebaseAuthService.
class FakeFirebaseAuth implements FirebaseAuth {
  /// Tên các hàm đã gọi, theo thứ tự.
  final calls = <String>[];

  /// Mã lỗi sẽ ném ra khi gọi hàm cùng tên, vd. `errors['signIn'] = '...'`.
  final errors = <String, String>{};

  /// Mã OTP đúng.
  String otpCode = '123456';

  /// true: Android tự đọc được SMS, không cần người dùng nhập mã.
  bool autoVerify = false;

  final _accounts = <String, FakeAccount>{};
  final _changes = StreamController<User?>.broadcast();
  FakeAccount? _current;

  void _call(String name) {
    calls.add(name);
    final code = errors[name];
    if (code != null) throw FirebaseAuthException(code: code);
  }

  UserCredential _signedIn(FakeAccount account) {
    _current = account;
    _changes.add(account);
    return FakeCredential(account);
  }

  FakeAccount addAccount(String uid, {String? email, String? displayName}) =>
      _accounts[email ?? uid] = FakeAccount(this, uid)
        ..email = email
        ..displayName = displayName;

  @override
  User? get currentUser => _current;

  /// Giống Firebase thật: vừa nghe là nhận ngay trạng thái hiện tại.
  @override
  Stream<User?> authStateChanges() => Stream.multi((listener) {
    listener.add(_current);
    listener.addStream(_changes.stream);
  });

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _call('createUser');
    return _signedIn(addAccount('uid-$email', email: email));
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _call('signIn');
    return _signedIn(_accounts[email]!);
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async => _call('resetPassword:$email');

  @override
  Future<void> verifyPhoneNumber({
    String? phoneNumber,
    PhoneMultiFactorInfo? multiFactorInfo,
    required PhoneVerificationCompleted verificationCompleted,
    required PhoneVerificationFailed verificationFailed,
    required PhoneCodeSent codeSent,
    required PhoneCodeAutoRetrievalTimeout codeAutoRetrievalTimeout,
    String? autoRetrievedSmsCodeForTesting,
    Duration timeout = const Duration(seconds: 30),
    int? forceResendingToken,
    MultiFactorSession? multiFactorSession,
  }) async {
    calls.add('sendOtp:$phoneNumber');
    final code = errors['sendOtp'];
    if (code != null) {
      return verificationFailed(FirebaseAuthException(code: code));
    }
    if (autoVerify) {
      return verificationCompleted(
        PhoneAuthProvider.credential(
          verificationId: phoneNumber!,
          smsCode: otpCode,
        ),
      );
    }
    codeSent(phoneNumber!, 7);
  }

  /// verificationId của bản giả chính là số điện thoại.
  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    _call('signInWithOtp');
    final otp = credential as PhoneAuthCredential;
    if (otp.smsCode != otpCode) {
      throw FirebaseAuthException(code: 'invalid-verification-code');
    }
    final phone = otp.verificationId!;
    final account = _accounts[phone] ?? addAccount(phone)
      ..phoneNumber = phone;
    return _signedIn(account);
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _changes.add(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAccount implements User {
  FakeAccount(this._auth, this.uid);

  final FakeFirebaseAuth _auth;
  @override
  final String uid;
  @override
  String? email;
  @override
  String? displayName;
  @override
  String? phoneNumber;
  @override
  bool emailVerified = false;

  @override
  Future<void> updateDisplayName(String? name) async {
    _auth._call('updateDisplayName');
    displayName = name;
  }

  @override
  Future<void> sendEmailVerification([ActionCodeSettings? settings]) async =>
      _auth._call('sendEmailVerification');

  @override
  Future<void> reload() async => _auth._call('reload');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCredential implements UserCredential {
  FakeCredential(this.user);

  @override
  final User? user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
