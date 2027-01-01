import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

/// Màn hình chờ xác minh email. Router chỉ cho vào app chính sau khi
/// `emailVerified == true`.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _poll;
  Timer? _cooldownTimer;
  int _cooldown = 0;

  /// Vừa bấm "Tôi đã xác minh" nhưng email vẫn chưa được xác minh.
  bool _notYet = false;

  @override
  void initState() {
    super.initState();
    // Tự kiểm tra ngầm mỗi 4 giây để người dùng bấm link xong là vào luôn
    // (không làm nút quay vòng, không xóa thông báo lỗi đang hiện).
    _poll = Timer.periodic(
      const Duration(seconds: 4),
      (_) => context.read<AuthProvider>().refreshEmailVerified(),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading) return;
    final verified = await auth.checkEmailVerified();
    if (!mounted) return;
    // Ghi ngay trong màn này: SnackBar sẽ theo sang trang chủ.
    setState(() => _notYet = !verified && auth.errorMessage == null);
    // Nếu đã xác minh, router tự chuyển vào trang chủ.
  }

  Future<void> _resend() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.resendVerificationEmail();
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, 'Đã gửi lại email xác minh.');
      _startCooldown();
    }
  }

  void _startCooldown() {
    setState(() => _cooldown = 60);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final email = auth.user?.email ?? '';
    final theme = Theme.of(context);
    return AuthScaffold(
      title: 'Xác minh email',
      showAppBar: false,
      children: [
        Icon(
          Icons.mark_email_unread_outlined,
          size: 72,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Xác minh email của bạn',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          'Chúng tôi đã gửi một link xác minh tới\n$email\n'
          'Hãy mở email, bấm vào link rồi quay lại đây. '
          'Nếu không thấy, kiểm tra cả thư mục Spam.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ErrorText(
          auth.errorMessage ??
              (_notYet
                  ? 'Email chưa được xác minh. Hãy bấm vào link trong email.'
                  : null),
        ),
        LoadingButton(
          label: 'Tôi đã xác minh',
          loading: auth.isLoading,
          onPressed: _check,
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: (auth.isLoading || _cooldown > 0) ? null : _resend,
          child: Text(
            _cooldown > 0
                ? 'Gửi lại email ($_cooldown s)'
                : 'Gửi lại email xác minh',
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: auth.isLoading ? null : auth.signOut,
          child: const Text('Đăng xuất / dùng email khác'),
        ),
      ],
    );
  }
}
