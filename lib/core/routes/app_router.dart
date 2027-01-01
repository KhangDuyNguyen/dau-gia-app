import 'package:go_router/go_router.dart';

import '../../features/auction/auction_routes.dart';
import '../../features/auth/auth_gate.dart';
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
      initialLocation: AppRoutes.splash,
      refreshListenable: auth.sessionChanges,
      // AuthGate: Splash -> Login / Xác minh email / Home (xem auth_gate.dart).
      redirect: (context, state) => authGateRedirect(
        initialized: auth.initialized,
        loggedIn: auth.isLoggedIn,
        needsEmailVerification: auth.needsEmailVerification,
        location: state.matchedLocation,
      ),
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
