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
        // TODO(khang): bật chuyển hướng khi xong đăng nhập, ví dụ:
        //   final loc = state.matchedLocation;
        //   final onAuthPage = authPaths.contains(loc);
        //   if (!auth.isLoggedIn && !onAuthPage) return AppRoutes.login;
        //   if (auth.isLoggedIn && onAuthPage) return AppRoutes.home;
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
