import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/common_widgets.dart';
import '../profile_validators.dart';
import '../services/account_service.dart';

/// Đổi mật khẩu (tài khoản email). Phụ trách: Hoàng.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AccountService>().changePassword(
        currentPassword: _current.text,
        newPassword: _new.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã đổi mật khẩu')));
      context.pop();
    } on AccountFailure catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Có lỗi không xác định. Vui lòng thử lại.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    prefixIcon: const Icon(Icons.lock_outline),
    border: const OutlineInputBorder(),
    suffixIcon: IconButton(
      tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
      onPressed: () => setState(() => _obscure = !_obscure),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final account = context.read<AccountService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Đổi mật khẩu')),
      body: !account.canChangePassword
          ? const EmptyView(
              message:
                  'Tài khoản đăng nhập bằng số điện thoại (OTP) không có mật '
                  'khẩu nên không cần đổi.',
              icon: Icons.phone_android,
            )
          : Form(
              key: _formKey,
              // Ô đang báo lỗi thì kiểm tra lại ngay khi gõ, để chữ đỏ mất đi.
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _current,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('Mật khẩu hiện tại'),
                    validator: Validators.passwordRequired,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _new,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('Mật khẩu mới (ít nhất 8 ký tự)'),
                    validator: (v) =>
                        ProfileValidators.newPassword(v, _current.text),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirm,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    decoration: _decoration('Nhập lại mật khẩu mới'),
                    validator: (v) => Validators.confirmPassword(v, _new.text),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Đổi mật khẩu'),
                  ),
                ],
              ),
            ),
    );
  }
}
