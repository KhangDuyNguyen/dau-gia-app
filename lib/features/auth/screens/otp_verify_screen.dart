import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({super.key, this.verificationId});

  /// Nhận từ PhoneLoginScreen qua `state.extra`. Sau khi "Gửi lại mã" thì
  /// dùng giá trị mới nhất lưu trong [AuthProvider].
  final String? verificationId;

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  static const int _resendSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  Timer? _timer;
  int _remaining = _resendSeconds;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _remaining = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) t.cancel();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // Thành công: đã đăng nhập, router tự chuyển vào trang chủ.
    await context.read<AuthProvider>().verifyOtp(_codeCtrl.text.trim());
  }

  Future<void> _resend() async {
    final auth = context.read<AuthProvider>();
    final phone = auth.phoneNumber;
    if (phone == null) return;
    final ok = await auth.sendOtp(phone, resend: true);
    if (!mounted) return;
    if (ok) {
      _codeCtrl.clear();
      _startCountdown();
      showAppSnack(context, 'Đã gửi lại mã OTP.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final hasSession = (auth.verificationId ?? widget.verificationId) != null;
    return AuthScaffold(
      title: 'Nhập mã OTP',
      children: [
        Text(
          'Mã OTP đã được gửi tới ${auth.phoneNumber ?? 'số điện thoại của bạn'}.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: TextFormField(
            controller: _codeCtrl,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 24, letterSpacing: 8),
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              hintText: '------',
              counterText: '',
              border: OutlineInputBorder(),
            ),
            validator: Validators.otp,
          ),
        ),
        const SizedBox(height: 16),
        if (!hasSession)
          const ErrorText('Phiên xác thực đã hết. Hãy quay lại và gửi lại mã.'),
        ErrorText(auth.errorMessage),
        LoadingButton(
          label: 'Xác nhận',
          loading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: (auth.isLoading || _remaining > 0) ? null : _resend,
          child: Text(
            _remaining > 0 ? 'Gửi lại mã sau $_remaining s' : 'Gửi lại mã',
          ),
        ),
      ],
    );
  }
}
