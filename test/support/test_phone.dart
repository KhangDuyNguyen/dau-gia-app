import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/core/routes/app_router.dart';
import 'package:dau_gia_app/core/theme/app_theme.dart';
import 'package:dau_gia_app/features/profile/services/my_bids_service.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/providers/auction_provider.dart';
import 'package:dau_gia_app/providers/auth_provider.dart';
import 'package:dau_gia_app/providers/bid_provider.dart';
import 'package:dau_gia_app/providers/favorites_provider.dart';
import 'package:dau_gia_app/services/auction_service.dart';
import 'package:dau_gia_app/services/auth_service.dart';
import 'package:dau_gia_app/services/bid_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_auction_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_bid_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_user_service.dart';
import 'package:dau_gia_app/services/local_db_service.dart';
import 'package:dau_gia_app/services/user_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth.dart';

/// Một "điện thoại" trong test: provider, service và màn hình THẬT của app,
/// chỉ thay Firestore bằng bản trong bộ nhớ [db] và đăng nhập sẵn [user].
/// Hai TestPhone dùng chung [db] giống hai máy cùng kết nối một project.
///
/// Có [home] thì mở thẳng màn hình đó. Không có thì chạy cả app với router
/// thật, bắt đầu từ màn chờ.
///
/// Lưu ý: Firestore giả không chạy firestore.rules (kiểm tra ở
/// tools/test_rules.mjs) và không giả lập tranh chấp giữa hai transaction (phải
/// thử với trình giả lập Firebase hoặc Firebase thật).
class TestPhone extends StatefulWidget {
  const TestPhone({
    super.key,
    required this.db,
    required this.prefs,
    this.user,
    this.home,
    this.auth,
    this.bidService,
    this.dark = false,
  });

  final FirebaseFirestore db;
  final SharedPreferences prefs;
  final FakeUser? user;
  final Widget? home;

  /// Truyền vào khi test tự điều khiển việc đăng nhập; khi đó [user] chỉ có
  /// tác dụng nếu đây là [FakeAuthService].
  final AuthService? auth;
  final BidService? bidService;
  final bool dark;

  @override
  State<TestPhone> createState() => _TestPhoneState();
}

class _TestPhoneState extends State<TestPhone> {
  late final AuthService _auth = widget.auth ?? FakeAuthService();
  late final _authProvider = AuthProvider(_auth, widget.prefs);
  late final _router = AppRouter.create(_authProvider);

  @override
  void initState() {
    super.initState();
    _authProvider; // đăng ký lắng nghe trước khi phát sự kiện đăng nhập
    if (_auth case final FakeAuthService fake) fake.emit(widget.user);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserService>(
          create: (_) => FirestoreUserService(db: widget.db),
        ),
        Provider<AuctionService>(
          create: (_) => FirestoreAuctionService(db: widget.db),
        ),
        Provider<MyBidsService>(
          create: (_) => FirestoreMyBidsService(db: widget.db),
        ),
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(
          create: (context) => AuctionProvider(context.read<AuctionService>()),
        ),
        ChangeNotifierProvider(
          create: (_) => BidProvider(
            widget.bidService ?? FirestoreBidService(db: widget.db),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(_FakeLocalDb()),
        ),
      ],
      child: widget.home == null
          ? MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: _theme,
              routerConfig: _router,
            )
          : MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _theme,
              home: widget.home,
            ),
    );
  }

  ThemeData get _theme => widget.dark ? AppTheme.dark : AppTheme.light;
}

class _FakeLocalDb implements LocalDbService {
  @override
  Future<List<LocalAuctionItem>> getFavorites() async => const [];

  @override
  Future<List<LocalAuctionItem>> getRecentlyViewed({int limit = 20}) async =>
      const [];

  @override
  Future<void> addRecentlyViewed(LocalAuctionItem item) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Phiên mẫu: khởi điểm 100.000, bước giá 10.000, người bán uid `seller`.
AuctionModel sampleAuction({
  String id = 'a1',
  String status = AuctionStatus.active,
  Duration endsIn = const Duration(hours: 1),
}) {
  final now = DateTime.now();
  return AuctionModel(
    id: id,
    title: 'Đồng hồ cổ',
    description: 'Còn chạy tốt',
    category: 'Đồ sưu tầm',
    startingPrice: 100000,
    currentPrice: 100000,
    bidIncrement: 10000,
    sellerId: 'seller',
    sellerName: 'Đạt',
    startTime: now.subtract(const Duration(days: 1)),
    endTime: now.add(endsIn),
    status: status,
  );
}

Future<void> seedAuction(FirebaseFirestore db, [AuctionModel? auction]) {
  final a = auction ?? sampleAuction();
  return db.collection(FirestoreCollections.auctions).doc(a.id).set(a.toMap());
}

Future<Map<String, dynamic>> readAuction(
  FirebaseFirestore db, [
  String id = 'a1',
]) async =>
    (await db.collection(FirestoreCollections.auctions).doc(id).get()).data()!;

/// Cho stream và transaction của Firestore giả chạy xong rồi vẽ lại.
/// (Không dùng pumpAndSettle vì đồng hồ đếm ngược cập nhật mỗi giây.)
Future<void> settleApp(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

/// Màn hình cao để toàn bộ nội dung màn chi tiết được dựng, không phải cuộn.
void useTallScreen(WidgetTester tester, {double width = 420}) {
  tester.view.physicalSize = Size(width, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
