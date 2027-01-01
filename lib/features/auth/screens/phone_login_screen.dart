import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import '../widgets/auth_widgets.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final phone = Validators.normalizePhone(_phoneCtrl.text)!;
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendOtp(phone);
    if (!mounted) return;
    // Nếu Android tự xác minh xong thì đã đăng nhập, router sẽ chuyển trang chủ.
    if (ok && !auth.isLoggedIn) {
      await context.push(AppRoutes.otpVerify, extra: auth.verificationId);
      if (mounted) auth.clearError(); // quay lại: bỏ lỗi của màn nhập mã
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AuthScaffold(
      title: 'Đăng nhập bằng SĐT',
      children: [
        const Text(
          'Nhập số điện thoại, chúng tôi sẽ gửi mã OTP gồm 6 chữ số qua SMS.',
          textAlign: TextAlign.center,
        ),
        if (kPhoneTestMode) ...[
          const SizedBox(height: 8),
          Text(
            'Chế độ demo: chỉ dùng số điện thoại test đã khai báo trong '
            'Firebase, nhập mã test tương ứng (không gửi SMS thật).',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
          ),
        ],
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Số điện thoại (vd: 0912345678)',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(),
            ),
            validator: Validators.phone,
          ),
        ),
        const SizedBox(height: 16),
        ErrorText(auth.errorMessage),
        LoadingButton(
          label: 'Gửi mã OTP',
          loading: auth.isLoading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
