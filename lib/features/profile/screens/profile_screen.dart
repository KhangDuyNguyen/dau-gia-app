import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../providers/auth_provider.dart';

/// Tab "Hồ sơ" trên trang chủ.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ')),
      body: UnderConstruction(
        screenName: 'Hồ sơ người dùng',
        owner: 'Hoàng',
        todos: const [
          'StreamBuilder UserService.watchUser(uid): ảnh, tên, email, SĐT',
          'Mục: Sửa hồ sơ, Đấu giá của tôi, Đã xem gần đây, Cài đặt',
        ],
        actions: [
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.editProfile),
            child: const Text('Sửa hồ sơ'),
          ),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.myAuctions),
            child: const Text('Đấu giá của tôi'),
          ),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.settings),
            child: const Text('Cài đặt'),
          ),
          FilledButton.tonal(
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}
