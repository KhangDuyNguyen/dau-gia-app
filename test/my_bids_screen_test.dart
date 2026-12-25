import 'dart:async';

import 'package:dau_gia_app/features/profile/models/my_bid_summary.dart';
import 'package:dau_gia_app/features/profile/screens/my_bids_screen.dart';
import 'package:dau_gia_app/features/profile/services/my_bids_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';
import 'support/test_phone.dart';

/// Phát danh sách theo ý test: Firestore giả không báo thay đổi cho collection
/// group nên không dựng lại được cảnh danh sách đổi thứ tự.
class _ManualMyBidsService implements MyBidsService {
  final controller = StreamController<List<MyBidSummary>>();

  @override
  Stream<List<MyBidSummary>> watchMyBids(String uid) => controller.stream;
}

MyBidSummary _summary(String id, int amount) => MyBidSummary(
  auctionId: id,
  myHighestAmount: amount,
  bidCount: 1,
  lastBidAt: DateTime(2026, 12, 23),
);

/// Mở màn lịch sử, trả về service để test tự phát danh sách.
Future<_ManualMyBidsService> _openScreen(
  WidgetTester tester,
  FakeFirebaseFirestore db,
) async {
  useTallScreen(tester);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final service = _ManualMyBidsService();
  addTearDown(service.controller.close);
  Widget phone(Widget home) =>
      TestPhone(db: db, prefs: prefs, user: FakeUser(uid: 'me'), home: home);

  await tester.pumpWidget(phone(const SizedBox()));
  await settleApp(tester); // đăng nhập xong mới mở màn hình
  await tester.pumpWidget(
    phone(
      Provider<MyBidsService>.value(
        value: service,
        child: const MyBidsScreen(),
      ),
    ),
  );
  return service;
}

void main() {
  testWidgets('phiên đã bị xóa thì ghi rõ, không treo ở "Đang tải..."', (
    tester,
  ) async {
    final service = await _openScreen(tester, FakeFirebaseFirestore());
    service.controller.add([_summary('a', 110000)]);
    await settleApp(tester);

    expect(find.text('Phiên đã bị xóa'), findsOneWidget);
    expect(find.text('Đang tải...'), findsNothing);
  });

  testWidgets('danh sách đổi thứ tự thì mỗi dòng vẫn đúng phiên của nó', (
    tester,
  ) async {
    final db = FakeFirebaseFirestore();
    await seedAuction(db, sampleAuction(id: 'a').copyWith(title: 'Phiên A'));
    await seedAuction(db, sampleAuction(id: 'b').copyWith(title: 'Phiên B'));
    final service = await _openScreen(tester, db);

    void expectRow(int index, String title, String amount) {
      final row = find.byType(ListTile).at(index);
      expect(
        find.descendant(of: row, matching: find.text(title)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.textContaining(amount)),
        findsOneWidget,
      );
    }

    service.controller.add([_summary('a', 110000), _summary('b', 120000)]);
    await settleApp(tester);
    expectRow(0, 'Phiên A', '110.000');
    expectRow(1, 'Phiên B', '120.000');

    // Vừa đặt thêm giá ở phiên B: B nhảy lên đầu.
    service.controller.add([_summary('b', 130000), _summary('a', 110000)]);
    await settleApp(tester);
    expectRow(0, 'Phiên B', '130.000');
    expectRow(1, 'Phiên A', '110.000');
  });
}
