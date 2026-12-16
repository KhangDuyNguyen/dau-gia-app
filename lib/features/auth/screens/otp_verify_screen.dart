import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class OtpVerifyScreen extends StatelessWidget {
  const OtpVerifyScreen({super.key, this.verificationId});

  /// Nhận từ PhoneLoginScreen qua `state.extra`.
  final String? verificationId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nhập mã OTP')),
      body: const UnderConstruction(
        screenName: 'Xác thực OTP',
        owner: 'Khang',
        todos: [
          'Ô nhập 6 số, nút Xác nhận',
          'Gọi AuthService.verifyOtp(verificationId, smsCode)',
          'Đếm ngược 60 giây rồi cho Gửi lại mã',
          'Lần đầu đăng nhập: tạo users/{uid}',
        ],
      ),
    );
  }
}
