import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import 'screens/change_password_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/my_auctions_screen.dart';
import 'screens/my_bids_screen.dart';
import 'screens/settings_screen.dart';

/// Route module profile. Hồ sơ và Yêu thích nằm trong tab của HomeShell.
final List<RouteBase> profileRoutes = [
  GoRoute(
    path: AppRoutes.editProfile,
    builder: (context, state) => const EditProfileScreen(),
  ),
  GoRoute(
    path: AppRoutes.changePassword,
    builder: (context, state) => const ChangePasswordScreen(),
  ),
  GoRoute(
    path: AppRoutes.myAuctions,
    builder: (context, state) => const MyAuctionsScreen(),
  ),
  GoRoute(
    path: AppRoutes.myBids,
    builder: (context, state) => const MyBidsScreen(),
  ),
  GoRoute(
    path: AppRoutes.recentViews,
    builder: (context, state) => const FavoritesScreen(initialTab: 1),
  ),
  GoRoute(
    path: AppRoutes.settings,
    builder: (context, state) => const SettingsScreen(),
  ),
];
