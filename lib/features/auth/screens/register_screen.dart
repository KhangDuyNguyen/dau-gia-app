import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký')),
      body: const UnderConstruction(
        screenName: 'Đăng ký tài khoản',
        owner: 'Khang',
        todos: [
          'Form họ tên, email, mật khẩu, nhập lại mật khẩu',
          'Gọi AuthService.registerWithEmail (tạo users/{uid}, gửi email xác minh)',
          'Chuyển sang màn hình Xác minh email',
        ],
      ),
    );
  }
}
