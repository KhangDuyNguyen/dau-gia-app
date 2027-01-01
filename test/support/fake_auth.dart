import 'dart:async';

import 'package:dau_gia_app/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;

/// User giả: chỉ có các thuộc tính mà app đọc.
class FakeUser implements User {
  FakeUser({
    this.uid = 'u1',
    this.email,
    this.emailVerified = false,
    this.displayName,
    this.phoneNumber,
  });

  @override
  final String uid;
  @override
  final String? email;
  @override
  bool emailVerified;
  @override
  final String? displayName;
  @override
  final String? phoneNumber;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// AuthService giả, không cần Firebase.
class FakeAuthService implements AuthService {
  final _controller = StreamController<User?>.broadcast();
  User? _current;
  int signOutCalls = 0;
  int verificationEmails = 0;
  final resetEmails = <String>[];
  final otpRequests = <({String phone, int? resendToken})>[];

  AuthFailure? signInError;
  AuthFailure? registerError;
  AuthFailure? resetError;
  AuthFailure? otpSendError;

  /// Mã OTP đúng; mã khác bị báo sai.
  static const otpCode = '123456';

  void emit(User? user) {
    _current = user;
    _controller.add(user);
  }

  @override
  User? get currentUser => _current;

  @override
  Stream<User?> authStateChanges() => _controller.stream;

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    emit(FakeUser(email: email, emailVerified: true));
  }

  /// Giống Firebase thật: sự kiện đăng nhập phát ra TRƯỚC khi có tên, sau đó
  /// updateDisplayName() thay currentUser bằng object mới mà không phát lại.
  @override
  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (registerError != null) throw registerError!;
    emit(FakeUser(email: email));
    await Future<void>.delayed(Duration.zero);
    _current = FakeUser(email: email, displayName: displayName);
  }

  @override
  Future<void> sendEmailVerification() async => verificationEmails++;

  /// Người dùng mở email và bấm vào link xác minh.
  void openVerificationLink() => (_current! as FakeUser).emailVerified = true;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (resetError != null) throw resetError!;
    resetEmails.add(email);
  }

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
    void Function()? onAutoVerified,
    int? resendToken,
  }) async {
    otpRequests.add((phone: phoneNumber, resendToken: resendToken));
    if (otpSendError != null) return onError(otpSendError!.message);
    onCodeSent('id-$phoneNumber', 7);
  }

  @override
  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    if (smsCode != otpCode) throw const AuthFailure('Mã OTP không đúng.');
    emit(FakeUser(phoneNumber: verificationId.substring(3)));
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    emit(null);
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async =>
      _current?.emailVerified ?? false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
