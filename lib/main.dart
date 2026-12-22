import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
// File này KHÔNG có trên Git. Tạo bằng `flutterfire configure`
// hoặc xin trưởng nhóm (xem README).
import 'firebase_options.dart';
import 'providers/auction_provider.dart';
import 'providers/auth_provider.dart';
import 'features/profile/services/account_service.dart';
import 'features/profile/services/my_bids_service.dart';
import 'providers/bid_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';
import 'services/auction_service.dart';
import 'services/auth_service.dart';
import 'services/bid_service.dart';
import 'services/firebase/firebase_auction_service.dart';
import 'services/firebase/firebase_auth_service.dart';
import 'services/firebase/firebase_bid_service.dart';
import 'services/firebase/firebase_user_service.dart';
import 'services/local/sqflite_local_db_service.dart';
import 'services/local_db_service.dart';
import 'services/user_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final localDb = SqfliteLocalDbService();
  await localDb.init();
  final favoritesProvider = FavoritesProvider(localDb);
  await favoritesProvider.load();

  // Tạo service ở một chỗ duy nhất; màn hình lấy qua context.read<XxxService>().
  final AuthService authService = FirebaseAuthService();
  final UserService userService = FirestoreUserService();
  final AuctionService auctionService = FirestoreAuctionService();
  final BidService bidService = FirestoreBidService();
  final authProvider = AuthProvider(authService, prefs);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<UserService>.value(value: userService),
        Provider<AuctionService>.value(value: auctionService),
        Provider<BidService>.value(value: bidService),
        Provider<LocalDbService>.value(value: localDb),
        Provider<AccountService>(create: (_) => FirebaseAccountService()),
        Provider<MyBidsService>(create: (_) => FirestoreMyBidsService()),
        ChangeNotifierProvider<FavoritesProvider>.value(
          value: favoritesProvider,
        ),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(create: (_) => AuctionProvider(auctionService)),
        ChangeNotifierProvider(create: (_) => BidProvider(bidService)),
      ],
      child: DauGiaApp(router: AppRouter.create(authProvider)),
    ),
  );
}

class DauGiaApp extends StatelessWidget {
  const DauGiaApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
