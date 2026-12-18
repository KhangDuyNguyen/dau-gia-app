import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Trạng thái đăng nhập cho UI và router. Phụ trách: Khang.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService) {
    _sub = _authService.authStateChanges().listen((user) {
      _user = user;
      _initialized = true;
      notifyListeners();
    });
  }

  final AuthService _authService;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _initialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Dữ liệu của luồng OTP (giữ ở provider để màn hình "Gửi lại mã" dùng lại).
  String? _verificationId;
  int? _resendToken;
  String? _phoneNumber;

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  /// false cho tới khi Firebase báo trạng thái lần đầu (dùng cho splash).
  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get verificationId => _verificationId;
  String? get phoneNumber => _phoneNumber;

  /// Đã đăng nhập bằng email nhưng chưa bấm link xác minh.
  /// (Tài khoản đăng nhập bằng SĐT không có email nên không bị chặn.)
  bool get needsEmailVerification {
    // Đọc trực tiếp từ service để luôn thấy trạng thái mới nhất sau khi reload().
    final u = _authService.currentUser;
    if (u == null) return false;
    final hasEmail = (u.email ?? '').isNotEmpty;
    return hasEmail && !u.emailVerified;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Chạy một thao tác, bật/tắt loading và gom lỗi tiếng Việt vào [errorMessage].
  /// Trả về true nếu thành công.
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Có lỗi không xác định. Vui lòng thử lại.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) => _run(
    () => _authService.signInWithEmail(email: email, password: password),
  );

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
  }) => _run(
    () => _authService.registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    ),
  );

  Future<bool> resendVerificationEmail() =>
      _run(_authService.sendEmailVerification);

  /// Tải lại user; nếu đã xác minh thì báo router chuyển vào trang chủ.
  Future<bool> checkEmailVerified() async {
    var verified = false;
    final ok = await _run(() async {
      verified = await _authService.reloadAndCheckEmailVerified();
    });
    return ok && verified;
  }

  Future<bool> resetPassword(String email) =>
      _run(() => _authService.sendPasswordResetEmail(email));

  /// Gửi OTP. Trả về true khi mã đã được gửi (hoặc Android tự xác minh xong).
  /// Gọi lại với [resend] = true để dùng resendToken cũ.
  Future<bool> sendOtp(String phoneNumber, {bool resend = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final completer = Completer<bool>();
    try {
      await _authService.sendOtp(
        phoneNumber: phoneNumber,
        resendToken: resend ? _resendToken : null,
        onCodeSent: (id, token) {
          _verificationId = id;
          _resendToken = token;
          _phoneNumber = phoneNumber;
          if (!completer.isCompleted) completer.complete(true);
        },
        onError: (message) {
          _errorMessage = message;
          if (!completer.isCompleted) completer.complete(false);
        },
        onAutoVerified: () {
          if (!completer.isCompleted) completer.complete(true);
        },
      );
      // Chờ tối đa 90 giây để tránh treo giao diện nếu không có phản hồi.
      return await completer.future.timeout(
        const Duration(seconds: 90),
        onTimeout: () {
          _errorMessage = 'Hết thời gian chờ gửi mã. Vui lòng thử lại.';
          return false;
        },
      );
    } catch (_) {
      _errorMessage ??= 'Không gửi được mã OTP. Vui lòng thử lại.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String smsCode) {
    final id = _verificationId;
    if (id == null) {
      _errorMessage = 'Phiên xác thực đã hết. Hãy gửi lại mã OTP.';
      notifyListeners();
      return Future.value(false);
    }
    return _run(
      () => _authService.verifyOtp(verificationId: id, smsCode: smsCode),
    );
  }

  Future<void> signOut() async {
    _verificationId = null;
    _resendToken = null;
    _phoneNumber = null;
    await _authService.signOut();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
