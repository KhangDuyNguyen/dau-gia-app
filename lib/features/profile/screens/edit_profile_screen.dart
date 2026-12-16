import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sửa hồ sơ')),
      body: const UnderConstruction(
        screenName: 'Sửa hồ sơ',
        owner: 'Hoàng',
        todos: [
          'Form tên hiển thị, SĐT, địa chỉ',
          'Đổi ảnh đại diện: URL hoặc ImageHelper (base64 < 300KB)',
          'Gọi UserService.updateUser',
        ],
      ),
    );
  }
}
