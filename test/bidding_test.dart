import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/core/utils/formatters.dart';
import 'package:dau_gia_app/features/auction/screens/auction_detail_screen.dart';
import 'package:dau_gia_app/features/bidding/widgets/bid_panel.dart';
import 'package:dau_gia_app/features/bidding/widgets/countdown_timer.dart';
import 'package:dau_gia_app/models/bid_model.dart';
import 'package:dau_gia_app/services/bid_service.dart';
import 'package:dau_gia_app/services/firebase/firebase_bid_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';
import 'support/test_phone.dart';

/// Đếm số lần mở listener lịch sử giá.
class _CountingBidService extends FirestoreBidService {
  _CountingBidService(FirebaseFirestore db) : super(db: db);
  int watchCalls = 0;

  @override
  Stream<List<BidModel>> watchBids(String auctionId, {int limit = 50}) {
    watchCalls++;
    return super.watchBids(auctionId, limit: limit);
  }
}

/// Đồng hồ máy chạy nhanh hơn server: server từ chối đóng phiên [rejects] lần
/// đầu, sau đó mới cho đóng.
class _EarlyClockBidService extends FirestoreBidService {
  _EarlyClockBidService(FirebaseFirestore db, this.rejects) : super(db: db);
  int rejects;

  @override
  Future<bool> closeAuctionIfExpired(String auctionId) async {
    if (rejects-- > 0) return false;
    return super.closeAuctionIfExpired(auctionId);
  }
}

/// Mạng chậm: mỗi lượt đặt giá mất 50ms mới tới server.
class _SlowBidService extends FirestoreBidService {
  _SlowBidService(FirebaseFirestore db) : super(db: db);

  @override
  Future<void> placeBid({
    required String auctionId,
    required int amount,
    required String bidderId,
    required String bidderName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return super.placeBid(
      auctionId: auctionId,
      amount: amount,
      bidderId: bidderId,
      bidderName: bidderName,
    );
  }
}

class _FailingBidService extends FirestoreBidService {
  _FailingBidService(FirebaseFirestore db, this.error) : super(db: db);
  final Object error;

  @override
  Future<void> placeBid({
    required String auctionId,
    required int amount,
    required String bidderId,
    required String bidderName,
  }) async => throw error;
}

/// Firestore từ chối transaction vì rules (vd. server thấy phiên đã hết giờ).
class _DeniedFirestore extends FakeFirebaseFirestore {
  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async => throw FirebaseException(
    plugin: 'cloud_firestore',
    code: 'permission-denied',
  );
}

/// Máy khác đóng phiên trước nên Firestore chạy lại transaction: lượt đầu bị
/// bỏ, lượt sau thấy phiên đã đóng.
class _RetryingFirestore extends FakeFirebaseFirestore {
  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    await super.runTransaction(transactionHandler);
    return super.runTransaction(transactionHandler);
  }
}

/// Độ tương phản (WCAG) thấp nhất giữa chữ [text] và nền đặc ngay dưới nó.
double _lowestContrast(WidgetTester tester, String text) {
  final elements = find.text(text).evaluate();
  expect(elements, isNotEmpty, reason: 'không thấy chữ "$text"');
  return elements.map((element) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byElementPredicate((e) => e == element),
        matching: find.byType(RichText),
      ),
    );
    late Color background;
    element.visitAncestorElements((e) {
      final color = switch (e.widget) {
        ColoredBox(:final color) => color,
        DecoratedBox(decoration: BoxDecoration(:final color?)) => color,
        Material(:final color?, :final type)
            when type != MaterialType.transparency =>
          color,
        _ => null,
      };
      if (color == null || color.a < 1) return true;
      background = color;
      return false;
    });
    final foreground = Color.alphaBlend(
      paragraph.text.style!.color!,
      background,
    );
    final a = foreground.computeLuminance();
    final b = background.computeLuminance();
    return (max(a, b) + 0.05) / (min(a, b) + 0.05);
  }).reduce(min);
}

void main() {
  late FakeFirebaseFirestore db;
  late SharedPreferences prefs;
  final binh = FakeUser(uid: 'binh', displayName: 'Bình', email: 'b@x.vn');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = FakeFirebaseFirestore();
  });

  TestPhone phone(
    Widget home, {
    FakeUser? user,
    BidService? bidService,
    bool dark = false,
  }) => TestPhone(
    db: db,
    prefs: prefs,
    user: user ?? binh,
    bidService: bidService,
    dark: dark,
    home: home,
  );

  const detail = AuctionDetailScreen(auctionId: 'a1');

  /// Hai lượt đặt giá có sẵn: Chi 110.000, 20 giây sau Bình 120.000.
  Future<void> seedTwoBids() async {
    await seedAuction(db);
    final auction = db.collection('auctions').doc('a1');
    Future<void> bid(String uid, String name, int amount, int secondsAgo) =>
        auction.collection('bids').add({
          'auctionId': 'a1',
          'bidderId': uid,
          'bidderName': name,
          'amount': amount,
          'createdAt': Timestamp.fromDate(
            DateTime.now().subtract(Duration(seconds: secondsAgo)),
          ),
        });
    await bid('chi', 'Chi', 110000, 30);
    await bid('binh', 'Bình', 120000, 10);
    await auction.update({
      'currentPrice': 120000,
      'highestBidderId': 'binh',
      'highestBidderName': 'Bình',
      'bidCount': 2,
    });
  }

  group('Lịch sử đặt giá', () {
    testWidgets('màn chi tiết hiện được khi đã có người đặt giá', (
      tester,
    ) async {
      useTallScreen(tester);
      await seedTwoBids();

      await tester.pumpWidget(phone(detail));
      await settleApp(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Lịch sử đặt giá (2 lượt)'), findsOneWidget);
      expect(find.text('Chi'), findsOneWidget);
    });

    testWidgets('đặt giá không làm mở lại listener Firestore', (tester) async {
      useTallScreen(tester);
      await seedAuction(db);
      final service = _CountingBidService(db);

      await tester.pumpWidget(phone(detail, bidService: service));
      await settleApp(tester);
      await tester.tap(find.textContaining('Đặt nhanh'));
      await settleApp(tester);
      tester.takeException(); // lỗi layout đã có test riêng ở trên

      expect(service.watchCalls, 1);
    });

    for (final dark in [false, true]) {
      testWidgets('đọc rõ chữ ở giao diện ${dark ? 'tối' : 'sáng'}', (
        tester,
      ) async {
        useTallScreen(tester);
        await seedTwoBids();

        await tester.pumpWidget(phone(detail, dark: dark));
        await settleApp(tester);

        final contrast = {
          for (final text in [
            'Bình', // lượt cao nhất
            'Chi',
            Formatters.currency(120000),
            Formatters.currency(110000),
            'Vừa xong',
            'Giá đặt tối thiểu: ${Formatters.currency(130000)}',
            'Thời gian còn lại',
          ])
            text: _lowestContrast(tester, text),
        };
        // 4.5 là mức WCAG AA cho chữ thường.
        expect(
          contrast..removeWhere((_, value) => value >= 4.5),
          isEmpty,
          reason: 'chữ khó đọc',
        );
      });
    }
  });

  group('Đặt giá', () {
    testWidgets('dùng tên trong hồ sơ, không phải "Người dùng"', (
      tester,
    ) async {
      useTallScreen(tester);
      await seedAuction(db);
      // Đăng nhập bằng SĐT: tài khoản Firebase không có tên, chỉ hồ sơ có.
      await db.collection('users').doc('khang').set({'displayName': 'Khang'});

      await tester.pumpWidget(
        phone(
          detail,
          user: FakeUser(uid: 'khang', phoneNumber: '+84900000001'),
        ),
      );
      await settleApp(tester);
      await tester.tap(find.textContaining('Đặt nhanh'));
      await settleApp(tester);

      expect((await readAuction(db))['highestBidderName'], 'Khang');
    });

    testWidgets('bấm đúp chỉ tính một lượt và không báo lỗi', (tester) async {
      useTallScreen(tester);
      await seedAuction(db);

      await tester.pumpWidget(phone(detail, bidService: _SlowBidService(db)));
      await settleApp(tester);
      await tester.tap(find.textContaining('Đặt nhanh'));
      await tester.tap(find.textContaining('Đặt nhanh'));
      await settleApp(tester);

      expect((await readAuction(db))['bidCount'], 1);
      expect(find.textContaining('Giá đặt phải lớn hơn'), findsNothing);
    });

    testWidgets('lỗi của phiên trước không hiện sang phiên khác', (
      tester,
    ) async {
      final service = _FailingBidService(db, const BidException('Lỗi cũ'));
      Widget panel(String id) => Scaffold(
        body: BidPanel(key: ValueKey(id), auction: sampleAuction(id: id)),
      );

      // Đăng nhập xong rồi mới mở phiên, như trong app thật.
      await tester.pumpWidget(phone(const SizedBox(), bidService: service));
      await settleApp(tester);
      await tester.pumpWidget(phone(panel('a1'), bidService: service));
      await settleApp(tester);
      await tester.tap(find.textContaining('Đặt nhanh'));
      await settleApp(tester);
      expect(find.text('Lỗi cũ'), findsOneWidget);

      await tester.pumpWidget(phone(panel('a2'), bidService: service));
      await settleApp(tester);
      expect(find.text('Lỗi cũ'), findsNothing);
    });

    test('server từ chối thì báo lý do, không bảo người dùng thử lại', () async {
      final denied = _DeniedFirestore();
      await expectLater(
        FirestoreBidService(db: denied).placeBid(
          auctionId: 'a1',
          amount: 110000,
          bidderId: 'binh',
          bidderName: 'Bình',
        ),
        throwsA(
          isA<BidException>().having(
            (e) => e.message,
            'message',
            'Không đặt được giá: phiên đã kết thúc hoặc giá vừa thay đổi',
          ),
        ),
      );
    });
  });

  group('Hết giờ', () {
    testWidgets('server từ chối đóng phiên thì tự thử lại', (tester) async {
      useTallScreen(tester);
      await seedAuction(db, sampleAuction(endsIn: Duration.zero));

      await tester.pumpWidget(
        phone(detail, bidService: _EarlyClockBidService(db, 2)),
      );
      await settleApp(tester);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect((await readAuction(db))['status'], AuctionStatus.ended);
    });

    test('nhiều máy cùng đóng phiên: chỉ máy đóng được mới trả về true', () async {
      await seedAuction(db, sampleAuction(endsIn: Duration.zero));
      final service = FirestoreBidService(db: db);
      expect(await service.closeAuctionIfExpired('a1'), isTrue);
      expect(await service.closeAuctionIfExpired('a1'), isFalse);

      final slower = _RetryingFirestore();
      await seedAuction(slower, sampleAuction(endsIn: Duration.zero));
      expect(
        await FirestoreBidService(db: slower).closeAuctionIfExpired('a1'),
        isFalse,
      );
    });

    testWidgets('hết giờ thì không còn nhắc lỗi đặt giá cũ', (tester) async {
      final service = _FailingBidService(db, const BidException('Lỗi cũ'));
      Widget panel({Duration endsIn = const Duration(hours: 1)}) =>
          Scaffold(body: BidPanel(auction: sampleAuction(endsIn: endsIn)));

      await tester.pumpWidget(phone(const SizedBox(), bidService: service));
      await settleApp(tester);
      await tester.pumpWidget(phone(panel(), bidService: service));
      await settleApp(tester);
      await tester.tap(find.textContaining('Đặt nhanh'));
      await settleApp(tester);
      expect(find.text('Lỗi cũ'), findsOneWidget);

      await tester.pumpWidget(
        phone(panel(endsIn: Duration.zero), bidService: service),
      );
      await settleApp(tester);
      expect(find.text('Phiên đấu giá đã hết hạn'), findsOneWidget);
      expect(find.text('Lỗi cũ'), findsNothing);
    });

    testWidgets('phiên đã hủy không đếm ngược nữa', (tester) async {
      await tester.pumpWidget(
        phone(
          Scaffold(
            body: CountdownTimer(
              auction: sampleAuction(status: AuctionStatus.cancelled),
            ),
          ),
        ),
      );
      await settleApp(tester);

      expect(find.text('Đã hủy'), findsWidgets);
      expect(find.text('Thời gian còn lại'), findsNothing);
    });

    testWidgets('màn chi tiết ghi người thắng', (tester) async {
      useTallScreen(tester);
      await seedTwoBids();
      await db.collection('auctions').doc('a1').update({
        'status': AuctionStatus.ended,
      });

      await tester.pumpWidget(phone(detail));
      await settleApp(tester);
      tester.takeException(); // lỗi layout đã có test riêng ở trên

      expect(find.text('Người thắng: Bình'), findsOneWidget);
    });
  });
}
