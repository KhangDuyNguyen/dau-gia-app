import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import 'screens/auction_detail_screen.dart';
import 'screens/auction_search_screen.dart';
import 'screens/create_auction_screen.dart';

/// Route module auction. Màn hình danh sách nằm trong tab của HomeShell.
/// Lưu ý: `/auction/create` phải đứng trước `/auction/:id`.
final List<RouteBase> auctionRoutes = [
  GoRoute(
    path: AppRoutes.search,
    builder: (context, state) => const AuctionSearchScreen(),
  ),
  GoRoute(
    path: AppRoutes.createAuction,
    builder: (context, state) => const CreateAuctionScreen(),
  ),
  GoRoute(
    path: AppRoutes.editAuction,
    builder: (context, state) =>
        CreateAuctionScreen(auctionId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.auctionDetail,
    builder: (context, state) =>
        AuctionDetailScreen(auctionId: state.pathParameters['id']!),
  ),
];
