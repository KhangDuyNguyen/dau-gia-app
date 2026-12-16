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
  // ignore: prefer_final_fields
  bool _isLoading = false; // sẽ được gán khi làm signIn/register
  String? _errorMessage;

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  /// false cho tới khi Firebase báo trạng thái lần đầu (dùng cho splash).
  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // TODO(khang): thêm signIn, register, sendOtp, verifyOtp, resetPassword...
  // theo mẫu: bật _isLoading, gọi _authService, bắt AuthFailure -> _errorMessage.

  Future<void> signOut() => _authService.signOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
