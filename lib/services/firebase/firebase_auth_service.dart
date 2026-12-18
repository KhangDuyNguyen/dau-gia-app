import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../auth_service.dart';
import 'auth_error_translator.dart';

/// Cài đặt AuthService bằng Firebase Authentication. Phụ trách: Khang.
///
/// Lưu ý: hồ sơ `users/{uid}` được tạo ngay tại đây (chỉ khi chưa tồn tại) để
/// đăng ký/OTP chạy độc lập, không phụ thuộc phần UserService của Hoàng.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(displayName.trim());
      await _createProfileIfMissing(
        user,
        displayName: displayName.trim(),
        email: email.trim(),
      );
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e);
    } on FirebaseException catch (e) {
      throw AuthFailure('Không lưu được hồ sơ người dùng (${e.code}).');
    }
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('Bạn chưa đăng nhập.');
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e);
    }
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e);
    }
    return _auth.currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e);
    }
  }

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
    void Function()? onAutoVerified,
    int? resendToken,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: resendToken,
        timeout: const Duration(seconds: 60),
        // Android có thể tự đọc SMS và đăng nhập luôn.
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            final result = await _auth.signInWithCredential(credential);
            await _createProfileIfMissing(
              result.user!,
              displayName: phoneNumber,
              phoneNumber: phoneNumber,
            );
            onAutoVerified?.call();
          } on FirebaseAuthException catch (e) {
            onError(authErrorMessage(e.code));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(authErrorMessage(e.code));
        },
        codeSent: (String verificationId, int? token) {
          onCodeSent(verificationId, token);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } on FirebaseAuthException catch (e) {
      onError(authErrorMessage(e.code));
    }
  }

  @override
  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final result = await _auth.signInWithCredential(credential);
      final user = result.user!;
      final phone = user.phoneNumber ?? '';
      await _createProfileIfMissing(
        user,
        displayName: phone.isEmpty ? 'Người dùng mới' : phone,
        phoneNumber: phone,
      );
    } on FirebaseAuthException catch (e) {
      throw translateAuthError(e);
    } on FirebaseException catch (e) {
      throw AuthFailure('Không lưu được hồ sơ người dùng (${e.code}).');
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  /// Tạo `users/{uid}` nếu chưa có (không ghi đè hồ sơ đã chỉnh sửa).
  Future<void> _createProfileIfMissing(
    User user, {
    required String displayName,
    String? email,
    String? phoneNumber,
  }) async {
    final ref = _db.collection(FirestoreCollections.users).doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;
    final now = DateTime.now();
    final profile = UserModel(
      uid: user.uid,
      displayName: displayName,
      email: email,
      phoneNumber: phoneNumber,
      createdAt: now,
      updatedAt: now,
    );
    await ref.set(profile.toMap());
  }
}
