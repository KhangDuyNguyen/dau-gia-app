import 'package:go_router/go_router.dart';

import '../../features/auction/auction_routes.dart';
import '../../features/auth/auth_routes.dart';
import '../../features/profile/profile_routes.dart';
import '../../providers/auth_provider.dart';
import '../widgets/home_shell.dart';
import 'app_routes.dart';

/// Router của app (go_router). Mỗi module khai báo route trong file
/// `features/<module>/<module>_routes.dart` của mình để tránh sửa chung file này.
class AppRouter {
  AppRouter._();

  static GoRouter create(AuthProvider auth) {
    return GoRouter(
      initialLocation: AppRoutes.login,
      refreshListenable: auth,
      redirect: (context, state) {
        // Chưa biết trạng thái đăng nhập (Firebase chưa trả lời) thì chờ.
        if (!auth.initialized) return null;

        final loc = state.matchedLocation;
        final onAuthPage = authPaths.contains(loc);

        // 1) Chưa đăng nhập: chỉ được ở các trang auth (trừ trang chờ xác minh email).
        if (!auth.isLoggedIn) {
          if (onAuthPage && loc != AppRoutes.verifyEmail) return null;
          return AppRoutes.login;
        }
        // 2) Đã đăng nhập bằng email nhưng chưa xác minh: chỉ ở trang xác minh.
        if (auth.needsEmailVerification) {
          return loc == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail;
        }
        // 3) Đã đăng nhập và hợp lệ: không cần ở các trang auth nữa.
        if (onAuthPage) return AppRoutes.home;
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomeShell(),
        ),
        ...authRoutes,
        ...auctionRoutes,
        ...profileRoutes,
      ],
    );
  }
}
