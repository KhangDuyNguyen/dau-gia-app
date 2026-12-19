import 'package:firebase_auth/firebase_auth.dart';

import '../auth_service.dart';

/// Dịch [FirebaseAuthException] sang [AuthFailure] có thông báo tiếng Việt.
AuthFailure translateAuthError(FirebaseAuthException e) {
  return AuthFailure(authErrorMessage(e.code));
}

/// Trả về câu thông báo tiếng Việt cho mã lỗi của Firebase Auth.
String authErrorMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Email không đúng định dạng.';
    case 'user-disabled':
      return 'Tài khoản này đã bị khóa.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      // Firebase mới gộp chung vào invalid-credential để không lộ email có tồn tại.
      return 'Email hoặc mật khẩu không đúng.';
    case 'email-already-in-use':
      return 'Email này đã được đăng ký. Hãy đăng nhập hoặc dùng email khác.';
    case 'weak-password':
      return 'Mật khẩu quá yếu, hãy dùng ít nhất 8 ký tự.';
    case 'operation-not-allowed':
      return 'Phương thức đăng nhập này chưa được bật trong Firebase.';
    case 'too-many-requests':
      return 'Bạn thao tác quá nhiều lần. Vui lòng thử lại sau ít phút.';
    case 'network-request-failed':
      return 'Không có kết nối mạng. Hãy kiểm tra Internet và thử lại.';
    case 'invalid-phone-number':
      return 'Số điện thoại không hợp lệ.';
    case 'invalid-verification-code':
      return 'Mã OTP không đúng.';
    case 'missing-verification-code':
      return 'Vui lòng nhập mã OTP.';
    case 'session-expired':
    case 'code-expired':
    case 'invalid-verification-id':
      return 'Mã OTP đã hết hạn. Hãy bấm "Gửi lại mã".';
    case 'quota-exceeded':
      return 'Đã hết lượt gửi SMS trong ngày. Hãy dùng số điện thoại thử nghiệm của Firebase.';
    case 'captcha-check-failed':
    case 'app-not-authorized':
    case 'missing-client-identifier':
      return 'Không xác minh được ứng dụng. Kiểm tra SHA-1 trong Firebase.';
    case 'requires-recent-login':
    case 'user-token-expired':
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    case 'missing-email':
      return 'Vui lòng nhập email.';
    case 'missing-password':
      return 'Vui lòng nhập mật khẩu.';
    case 'missing-phone-number':
      return 'Vui lòng nhập số điện thoại.';
    case 'channel-error':
      // FlutterFire trả mã này khi email/mật khẩu bị để trống.
      return 'Vui lòng nhập đầy đủ thông tin.';
    case 'credential-already-in-use':
    case 'account-exists-with-different-credential':
      return 'Thông tin đăng nhập này đã gắn với một tài khoản khác.';
    case 'expired-action-code':
    case 'invalid-action-code':
      return 'Link đã hết hạn hoặc đã được dùng. Hãy yêu cầu gửi lại.';
    case 'invalid-recaptcha-token':
    case 'missing-recaptcha-token':
      return 'Xác minh chống robot thất bại. Vui lòng thử lại.';
    case 'internal-error':
      return 'Máy chủ xác thực đang gặp sự cố. Vui lòng thử lại sau.';
    default:
      return 'Có lỗi xảy ra ($code). Vui lòng thử lại.';
  }
}
