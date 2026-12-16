import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';

class PhoneLoginScreen extends StatelessWidget {
  const PhoneLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập bằng SĐT')),
      body: UnderConstruction(
        screenName: 'Nhập số điện thoại',
        owner: 'Khang',
        todos: const [
          'Nhập SĐT, chuẩn hóa 0xxx -> +84xxx',
          'Gọi AuthService.sendOtp, nhận verificationId',
          'Chuyển sang màn hình nhập OTP (extra: verificationId)',
        ],
        actions: [
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.otpVerify),
            child: const Text('Xem màn hình nhập OTP'),
          ),
        ],
      ),
    );
  }
}
