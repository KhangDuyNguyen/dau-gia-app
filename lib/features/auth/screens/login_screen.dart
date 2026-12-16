import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập')),
      body: UnderConstruction(
        screenName: 'Đăng nhập',
        owner: 'Khang',
        todos: const [
          'Form email + mật khẩu, validate',
          'Chặn đăng nhập nếu email chưa xác minh -> chuyển VerifyEmail',
          'Nhớ email gần nhất bằng shared_preferences',
        ],
        actions: [
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.register),
            child: const Text('Đăng ký'),
          ),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.phoneLogin),
            child: const Text('Đăng nhập bằng số điện thoại (OTP)'),
          ),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.forgotPassword),
            child: const Text('Quên mật khẩu'),
          ),
          FilledButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Vào trang chủ (tạm, xóa khi xong auth)'),
          ),
        ],
      ),
    );
  }
}
