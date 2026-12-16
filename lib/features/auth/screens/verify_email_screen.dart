import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xác minh email')),
      body: const UnderConstruction(
        screenName: 'Xác minh email',
        owner: 'Khang',
        todos: [
          'Thông báo đã gửi link xác minh tới email',
          'Nút "Tôi đã xác minh" -> AuthService.reloadAndCheckEmailVerified',
          'Nút Gửi lại email, nút Đăng xuất',
        ],
      ),
    );
  }
}
