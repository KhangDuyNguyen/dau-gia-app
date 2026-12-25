import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../services/auth_service.dart';

/// Trạng thái đăng nhập cho UI và router. Phụ trách: Khang.
///
/// Ghi nhớ phiên: Firebase tự lưu phiên đăng nhập trên máy. shared_preferences
/// lưu lựa chọn "Ghi nhớ đăng nhập" và email gần nhất. Nếu người dùng bỏ chọn
/// ghi nhớ, lần mở app sau phiên cũ bị đăng xuất và phải đăng nhập lại.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService, this._prefs) {
    _sub = _authService.authStateChanges().listen(_onAuthStateChanged);
  }

  final AuthService _authService;
  final SharedPreferences _prefs;
  StreamSubscription<User?>? _sub;

  Future<void> _onAuthStateChanged(User? user) async {
    // Sự kiện đầu tiên = phiên khôi phục từ lần mở app trước.
    if (!_initialized && user != null && !rememberMe) {
      await _authService.signOut();
      user = null;
    }
    _user = user;
    _initialized = true;
    notifyListeners();
  }

  /// Chỉ báo khi phải chọn lại màn hình: đăng nhập, đăng xuất, xác minh xong.
  ///
  /// Router nghe cái này chứ không nghe cả AuthProvider. Mỗi lần được báo,
  /// router dựng lại đường dẫn hiện tại; trúng lúc người dùng bấm Quay lại thì
  /// trang vừa đóng hiện lại.
  Listenable get sessionChanges => _session;
  final _session = ValueNotifier((false, false, false));

  @override
  void notifyListeners() {
    _session.value = (_initialized, isLoggedIn, needsEmailVerification);
    super.notifyListeners();
  }

  User? _user;
  bool _initialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Dữ liệu của luồng OTP (giữ ở provider để màn hình "Gửi lại mã" dùng lại).
  String? _verificationId;
  int? _resendToken;
  String? _phoneNumber;

  /// Luôn đọc bản mới nhất từ service: sau updateDisplayName() hoặc reload(),
  /// Firebase tạo object User mới, còn object trong sự kiện đăng nhập vẫn giữ
  /// dữ liệu cũ (vd. vừa đăng ký xong thì displayName = null).
  User? get user => _user == null ? null : _authService.currentUser ?? _user;
  bool get isLoggedIn => _user != null;

  /// false cho tới khi Firebase báo trạng thái lần đầu (dùng cho splash).
  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get verificationId => _verificationId;
  String? get phoneNumber => _phoneNumber;

  /// Ô "Ghi nhớ đăng nhập" (mặc định bật).
  bool get rememberMe => _prefs.getBool(PrefKeys.rememberMe) ?? true;

  Future<void> setRememberMe(bool value) async {
    await _prefs.setBool(PrefKeys.rememberMe, value);
    notifyListeners();
  }

  /// Email đăng nhập gần nhất, để điền sẵn ở màn hình Đăng nhập.
  String? get lastEmail => _prefs.getString(PrefKeys.lastEmail);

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

  Future<bool> signIn(String email, String password) => _run(() async {
    await _authService.signInWithEmail(email: email, password: password);
    await _prefs.setString(PrefKeys.lastEmail, email.trim());
  });

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
  }) => _run(() async {
    await _authService.registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    await _prefs.setString(PrefKeys.lastEmail, email.trim());
  });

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

  /// Kiểm tra ngầm (hẹn giờ ở màn chờ xác minh): không bật loading, không xóa
  /// lỗi đang hiện. Chỉ báo router khi email đã được xác minh.
  Future<void> refreshEmailVerified() async {
    try {
      if (await _authService.reloadAndCheckEmailVerified()) notifyListeners();
    } catch (_) {
      // Lỗi mạng tạm thời: bỏ qua, lần hẹn giờ sau thử lại.
    }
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
          if (!completer.isCompleted) {
            completer.complete(false);
          } else {
            // Lỗi đến muộn (vd. Android tự xác minh thất bại sau khi đã gửi mã).
            notifyListeners();
          }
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
    _session.dispose();
    super.dispose();
  }
}
