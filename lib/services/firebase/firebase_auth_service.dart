import 'package:firebase_auth/firebase_auth.dart';

import '../auth_service.dart';

/// Cài đặt AuthService bằng Firebase Authentication.
/// Phụ trách: Khang. Các hàm còn `UnimplementedError` là CHƯA làm.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) {
    throw UnimplementedError('TODO(khang): registerWithEmail');
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) {
    throw UnimplementedError('TODO(khang): signInWithEmail');
  }

  @override
  Future<void> sendEmailVerification() {
    throw UnimplementedError('TODO(khang): sendEmailVerification');
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() {
    throw UnimplementedError('TODO(khang): reloadAndCheckEmailVerified');
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    throw UnimplementedError('TODO(khang): sendPasswordResetEmail');
  }

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
    void Function()? onAutoVerified,
    int? resendToken,
  }) {
    throw UnimplementedError('TODO(khang): sendOtp (verifyPhoneNumber)');
  }

  @override
  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) {
    throw UnimplementedError('TODO(khang): verifyOtp');
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
