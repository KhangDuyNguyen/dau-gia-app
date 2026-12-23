import 'package:firebase_auth/firebase_auth.dart';

/// Đổi mật khẩu tài khoản email. Phụ trách: Hoàng.
///
/// Tách khỏi AuthService (của Khang) để không sửa chung file. Firebase bắt
/// đăng nhập lại gần đây trước khi đổi mật khẩu, nên phải nhập mật khẩu cũ.
abstract class AccountService {
  /// true nếu tài khoản hiện tại đăng nhập bằng email + mật khẩu.
  bool get canChangePassword;

  /// Ném [AccountFailure] (tiếng Việt) nếu thất bại.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class AccountFailure implements Exception {
  const AccountFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class FirebaseAccountService implements AccountService {
  FirebaseAccountService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  bool get canChangePassword {
    final user = _auth.currentUser;
    if (user == null || (user.email ?? '').isEmpty) return false;
    return user.providerData.any(
      (p) => p.providerId == EmailAuthProvider.PROVIDER_ID,
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || !canChangePassword) {
      throw const AccountFailure(
        'Tài khoản đăng nhập bằng số điện thoại không có mật khẩu để đổi.',
      );
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AccountFailure(translateAccountError(e.code));
    }
  }
}

/// Dịch mã lỗi Firebase khi đổi mật khẩu sang tiếng Việt.
String translateAccountError(String code) {
  switch (code) {
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'Mật khẩu hiện tại không đúng.';
    case 'weak-password':
      return 'Mật khẩu mới quá yếu.';
    case 'requires-recent-login':
      return 'Phiên đăng nhập đã cũ. Hãy đăng xuất, đăng nhập lại rồi thử lại.';
    case 'too-many-requests':
      return 'Thử quá nhiều lần. Vui lòng đợi một lát.';
    case 'network-request-failed':
      return 'Không có kết nối mạng.';
    case 'user-mismatch':
    case 'user-not-found':
      return 'Tài khoản không còn tồn tại. Hãy đăng nhập lại.';
    default:
      return 'Không đổi được mật khẩu ($code).';
  }
}
