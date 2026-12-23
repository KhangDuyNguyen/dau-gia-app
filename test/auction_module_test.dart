import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/features/auction/auction_validators.dart';
import 'package:dau_gia_app/features/auction/screens/auction_detail_screen.dart';
import 'package:dau_gia_app/features/auction/screens/auction_search_screen.dart';
import 'package:dau_gia_app/features/auction/screens/create_auction_screen.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/services/auction_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_auction_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';
import 'support/test_phone.dart';

/// Test module auction với Firestore giả. Phụ trách: Đạt.
/// (Firestore giả không chạy firestore.rules, quyền phải thử với Firebase thật.)
void main() {
  late FakeFirebaseFirestore db;
  late FirestoreAuctionService service;

  setUp(() {
    db = FakeFirebaseFirestore();
    service = FirestoreAuctionService(db: db);
  });

  Future<bool> exists(String id) async =>
      (await db.collection('auctions').doc(id).get()).exists;

  Future<void> addBid() => db.collection('auctions').doc('a1').update({
    'bidCount': 1,
    'currentPrice': 110000,
    'highestBidderId': 'binh',
    'highestBidderName': 'Bình',
  });

  final isAuctionError = throwsA(isA<AuctionException>());

  group('FirestoreAuctionService', () {
    test('tạo phiên luôn bắt đầu từ giá khởi điểm, chưa có lượt đặt', () async {
      final id = await service.createAuction(
        sampleAuction().copyWith(currentPrice: 999999),
      );
      final data = await readAuction(db, id);
      expect(data['currentPrice'], 100000);
      expect(data['bidCount'], 0);
      expect(data['status'], AuctionStatus.active);
      expect(data['createdAt'], isNotNull);
    });

    test('sửa giá khởi điểm thì giá hiện tại đổi theo', () async {
      await seedAuction(db);
      await service.updateAuction('a1', {
        'title': 'Tên Mới',
        'startingPrice': 200000,
      });
      final data = await readAuction(db);
      expect(data['title'], 'Tên Mới');
      expect(data['titleLower'], 'tên mới');
      expect(data['currentPrice'], 200000);
    });

    test('đã có người đặt giá thì không sửa, hủy, xóa được', () async {
      await seedAuction(db);
      await addBid();
      await expectLater(
        service.updateAuction('a1', {'title': 'Khác'}),
        isAuctionError,
      );
      await expectLater(service.cancelAuction('a1'), isAuctionError);
      await expectLater(service.deleteAuction('a1'), isAuctionError);
      final data = await readAuction(db);
      expect(data['title'], 'Đồng hồ cổ');
      expect(data['status'], AuctionStatus.active);
    });

    test('hết giờ thì không sửa, hủy được nhưng vẫn xóa được', () async {
      await seedAuction(db, sampleAuction(endsIn: const Duration(minutes: -1)));
      await expectLater(
        service.updateAuction('a1', {'title': 'Khác'}),
        isAuctionError,
      );
      await expectLater(service.cancelAuction('a1'), isAuctionError);
      await service.deleteAuction('a1');
      expect(await exists('a1'), isFalse);
    });

    test('xóa phiên không tồn tại thì báo lỗi', () async {
      await expectLater(service.deleteAuction('khong-co'), isAuctionError);
    });

    test('danh sách "đã kết thúc" gồm cả phiên quá giờ chưa ai đóng', () async {
      await seedAuction(db, sampleAuction(id: 'dang-mo'));
      await seedAuction(
        db,
        sampleAuction(id: 'qua-gio', endsIn: const Duration(minutes: -1)),
      );
      await seedAuction(
        db,
        sampleAuction(id: 'da-huy', status: AuctionStatus.cancelled),
      );
      Future<List<String>> ids(String? status) async => [
        for (final a
            in await service
                .watchAuctions(filter: AuctionFilter(status: status))
                .first)
          a.id,
      ];
      expect(await ids(AuctionStatus.active), ['dang-mo']);
      expect(await ids(AuctionStatus.ended), ['qua-gio']);
      expect(await ids(AuctionStatus.cancelled), ['da-huy']);
      expect(await ids(null), hasLength(3));
    });
  });

  test('priceRange: bỏ trống được, "từ" không lớn hơn "đến"', () {
    expect(AuctionValidators.priceRange('', ''), isNull);
    expect(AuctionValidators.priceRange('100.000', ''), isNull);
    expect(AuctionValidators.priceRange('', '500000'), isNull);
    expect(AuctionValidators.priceRange('100000', '100000'), isNull);
    expect(AuctionValidators.priceRange('500000', '100000'), isNotNull);
    expect(AuctionValidators.priceRange('abc', ''), isNotNull);
  });

  group('Màn hình', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    /// Đăng nhập trước rồi mới mở [home], giống lúc dùng app thật.
    Future<void> open(
      WidgetTester tester,
      Widget home, {
      String uid = 'seller',
    }) async {
      useTallScreen(tester);
      final user = FakeUser(uid: uid, displayName: 'Đạt');
      for (final screen in [const SizedBox(), home]) {
        await tester.pumpWidget(
          TestPhone(db: db, prefs: prefs, user: user, home: screen),
        );
        await settleApp(tester);
      }
    }

    /// Chờ hết hiệu ứng mở/đóng menu, hộp thoại.
    Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await settleApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await settleApp(tester);
    }

    final menu = find.byIcon(Icons.more_vert);

    testWidgets('chủ phiên xóa phiên sau khi xác nhận', (tester) async {
      await seedAuction(db);
      await open(tester, const AuctionDetailScreen(auctionId: 'a1'));

      await tapAndWait(tester, menu);
      await tapAndWait(tester, find.text('Xóa phiên'));
      await tapAndWait(tester, find.text('Không'));
      expect(await exists('a1'), isTrue);

      await tapAndWait(tester, menu);
      await tapAndWait(tester, find.text('Xóa phiên'));
      await tapAndWait(tester, find.widgetWithText(FilledButton, 'Xóa phiên'));
      expect(await exists('a1'), isFalse);
      expect(find.text('Đã xóa phiên đấu giá'), findsOneWidget);
    });

    testWidgets('phiên đã hủy chỉ còn mục Xóa', (tester) async {
      await seedAuction(db, sampleAuction(status: AuctionStatus.cancelled));
      await open(tester, const AuctionDetailScreen(auctionId: 'a1'));
      await tapAndWait(tester, menu);
      expect(find.text('Xóa phiên'), findsOneWidget);
      expect(find.text('Sửa phiên'), findsNothing);
      expect(find.text('Hủy phiên'), findsNothing);
    });

    testWidgets('người khác không thấy menu', (tester) async {
      await seedAuction(db);
      await open(
        tester,
        const AuctionDetailScreen(auctionId: 'a1'),
        uid: 'binh',
      );
      expect(find.text('Đồng hồ cổ'), findsOneWidget);
      expect(menu, findsNothing);
    });

    testWidgets('phiên đã có người đặt thì chủ phiên không thấy menu', (
      tester,
    ) async {
      await seedAuction(db);
      await addBid();
      await open(tester, const AuctionDetailScreen(auctionId: 'a1'));
      expect(find.text('Đồng hồ cổ'), findsOneWidget);
      expect(menu, findsNothing);
    });

    testWidgets('tìm kiếm: lọc theo khoảng giá rồi bỏ lọc', (tester) async {
      AuctionModel item(String id, int price) =>
          sampleAuction(id: id)
              .copyWith(title: id, startingPrice: price, currentPrice: price);
      await seedAuction(db, item('re', 50000));
      await seedAuction(db, item('vua', 300000));
      await seedAuction(db, item('dat', 900000));
      await open(tester, const AuctionSearchScreen());
      expect(find.text('Tìm thấy 3 phiên'), findsOneWidget);

      // Thanh lọc cuộn ngang, chip ở cuối chỉ được dựng khi cuộn tới.
      Future<void> scrollBarTo(String text) async {
        await tester.scrollUntilVisible(
          find.text(text),
          80,
          scrollable: find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        );
        await settleApp(tester);
      }

      final dialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await scrollBarTo('Mọi mức giá');
      await tapAndWait(tester, find.text('Mọi mức giá'));
      await tester.enterText(dialogFields.first, '500000');
      await tester.enterText(dialogFields.last, '100000');
      await tapAndWait(tester, find.text('Áp dụng'));
      expect(find.textContaining('không được lớn hơn'), findsOneWidget);

      await tester.enterText(dialogFields.first, '100.000');
      await tester.enterText(dialogFields.last, '500.000');
      await tapAndWait(tester, find.text('Áp dụng'));
      expect(find.text('Tìm thấy 1 phiên'), findsOneWidget);
      expect(find.text('vua'), findsOneWidget);

      await scrollBarTo('Xóa lọc');
      await tapAndWait(tester, find.text('Xóa lọc'));
      expect(find.text('Tìm thấy 3 phiên'), findsOneWidget);
    });

    testWidgets('form đăng sản phẩm bỏ trống thì báo lỗi, không ghi dữ liệu', (
      tester,
    ) async {
      await open(tester, const CreateAuctionScreen());
      await tapAndWait(
        tester,
        find.widgetWithText(FilledButton, 'Đăng sản phẩm'),
      );
      expect(find.text('Vui lòng nhập tên sản phẩm'), findsOneWidget);
      expect(find.text('Vui lòng nhập mô tả'), findsOneWidget);
      expect(find.text('Vui lòng chọn danh mục'), findsOneWidget);
      expect(find.text('Vui lòng nhập giá khởi điểm'), findsOneWidget);
      expect((await db.collection('auctions').get()).docs, isEmpty);
    });
  });
}
