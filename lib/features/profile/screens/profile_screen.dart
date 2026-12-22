import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/favorites_provider.dart';
import '../../../services/user_service.dart';
import '../widgets/profile_avatar.dart';

/// Tab "Hồ sơ" trên trang chủ: thông tin `users/{uid}` realtime + menu.
/// Phụ trách: Hoàng.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _uid;
  Stream<UserModel?>? _stream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthProvider>().user?.uid;
    if (uid != _uid) {
      _uid = uid;
      _stream = uid == null ? null : context.read<UserService>().watchUser(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: authUser == null
          ? const LoadingView()
          : StreamBuilder<UserModel?>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting &&
                    !snap.hasData) {
                  return const LoadingView();
                }
                // Chưa có document (hoặc lỗi mạng): lấy tạm từ tài khoản.
                final profile =
                    snap.data ??
                    UserModel(
                      uid: authUser.uid,
                      displayName: authUser.displayName ?? '',
                      email: authUser.email,
                      phoneNumber: authUser.phoneNumber,
                    );
                return _ProfileBody(profile: profile, loadError: snap.hasError);
              },
            ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile, required this.loadError});

  final UserModel profile;
  final bool loadError;

  Future<void> _signOut(BuildContext context) async {
    final ok = await confirmSignOut(context);
    if (!ok || !context.mounted) return;
    await context.read<AuthProvider>().signOut();
    if (context.mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorites = context.watch<FavoritesProvider>();
    final name = profile.displayName.trim().isEmpty
        ? 'Chưa đặt tên'
        : profile.displayName;
    String orDash(String? v) => (v == null || v.isEmpty) ? 'Chưa cập nhật' : v;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const SizedBox(height: 24),
        Center(
          child: ProfileAvatar(
            name: profile.displayName,
            avatarBase64: profile.avatarBase64,
            avatarUrl: profile.avatarUrl,
            radius: 48,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        if (loadError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Không tải được hồ sơ từ máy chủ, đang hiện thông tin tài khoản.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 16),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(orDash(profile.email)),
              ),
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Số điện thoại'),
                subtitle: Text(orDash(profile.phoneNumber)),
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Địa chỉ'),
                subtitle: Text(orDash(profile.address)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _MenuTile(
          icon: Icons.edit_outlined,
          title: 'Sửa hồ sơ',
          onTap: () => context.push(AppRoutes.editProfile),
        ),
        _MenuTile(
          icon: Icons.lock_outline,
          title: 'Đổi mật khẩu',
          onTap: () => context.push(AppRoutes.changePassword),
        ),
        const Divider(),
        _MenuTile(
          icon: Icons.storefront_outlined,
          title: 'Phiên đấu giá của tôi',
          subtitle: 'Các phiên bạn đã đăng bán',
          onTap: () => context.push(AppRoutes.myAuctions),
        ),
        _MenuTile(
          icon: Icons.gavel,
          title: 'Lịch sử đặt giá của tôi',
          subtitle: 'Đang dẫn đầu / bị vượt / thắng / thua',
          onTap: () => context.push(AppRoutes.myBids),
        ),
        _MenuTile(
          icon: Icons.history,
          title: 'Xem gần đây',
          subtitle: '${favorites.recent.length} phiên',
          onTap: () => context.push(AppRoutes.recentViews),
        ),
        const Divider(),
        _MenuTile(
          icon: Icons.settings_outlined,
          title: 'Cài đặt',
          onTap: () => context.push(AppRoutes.settings),
        ),
        _MenuTile(
          icon: Icons.logout,
          title: 'Đăng xuất',
          color: theme.colorScheme.error,
          onTap: () => _signOut(context),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: color == null ? null : TextStyle(color: color)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

/// Hộp thoại xác nhận đăng xuất (dùng ở Hồ sơ và Cài đặt).
Future<bool> confirmSignOut(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Đăng xuất?'),
      content: const Text('Bạn sẽ cần đăng nhập lại để tiếp tục đấu giá.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Đăng xuất'),
        ),
      ],
    ),
  );
  return ok == true;
}
