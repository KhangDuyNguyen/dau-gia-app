import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
    // Xóa lỗi cũ (nếu có) khi vào màn hình.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  /// Điền sẵn email đăng nhập gần nhất.
  Future<void> _loadLastEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getString(PrefKeys.lastEmail);
    if (last != null && mounted && _emailCtrl.text.isEmpty) {
      _emailCtrl.text = last;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final email = _emailCtrl.text.trim();
    final ok = await auth.signIn(email, _passwordCtrl.text);
    if (ok) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(PrefKeys.lastEmail, email);
      // Router tự chuyển: chưa xác minh email -> VerifyEmail, đã xác minh -> Home.
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    return AuthScaffold(
      title: 'Đăng nhập',
      showAppBar: false,
      children: [
        Icon(Icons.gavel, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          AppConstants.appName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: Validators.email,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: Validators.passwordRequired,
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.push(AppRoutes.forgotPassword),
            child: const Text('Quên mật khẩu?'),
          ),
        ),
        ErrorText(auth.errorMessage),
        LoadingButton(
          label: 'Đăng nhập',
          loading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: auth.isLoading
              ? null
              : () => context.push(AppRoutes.phoneLogin),
          icon: const Icon(Icons.phone_android),
          label: const Text('Đăng nhập bằng số điện thoại (OTP)'),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.register),
          child: const Text('Chưa có tài khoản? Đăng ký'),
        ),
      ],
    );
  }
}
