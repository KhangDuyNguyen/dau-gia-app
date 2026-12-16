import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quên mật khẩu')),
      body: const UnderConstruction(
        screenName: 'Quên mật khẩu',
        owner: 'Khang',
        todos: [
          'Nhập email, gọi AuthService.sendPasswordResetEmail',
          'Thông báo đã gửi link đặt lại mật khẩu',
        ],
      ),
    );
  }
}
