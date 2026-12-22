import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/core/utils/formatters.dart';
import 'package:dau_gia_app/features/auction/screens/auction_detail_screen.dart';
import 'package:dau_gia_app/features/profile/screens/my_auctions_screen.dart';
import 'package:dau_gia_app/features/profile/screens/my_bids_screen.dart';
import 'package:dau_gia_app/services/firebase/firebase_auction_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';
import 'support/test_phone.dart';

/// Thử luồng chính của đồ án trên 3 "máy" dùng chung dữ liệu: Đạt đăng bán,
/// Bình và Chi đặt giá qua lại, hết giờ thì phiên tự đóng và có người thắng.
/// Đi qua code của cả ba module auction, bidding và profile.
void main() {
  testWidgets('3 máy cùng xem một phiên từ lúc đăng bán tới lúc có người thắng', (
    tester,
  ) async {
    useTallScreen(tester, width: 1260);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = FakeFirebaseFirestore();
    final users = {
      'dat': FakeUser(uid: 'seller', displayName: 'Đạt'),
      'binh': FakeUser(uid: 'binh', displayName: 'Bình'),
      'chi': FakeUser(uid: 'chi', displayName: 'Chi'),
    };

    /// Mở cùng lúc 3 máy, mỗi máy một màn hình.
    Future<void> openPhones(Map<String, Widget> screens) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              for (final MapEntry(key: name, value: user) in users.entries)
                Expanded(
                  child: TestPhone(
                    key: ValueKey(name),
                    db: db,
                    prefs: prefs,
                    user: user,
                    home: screens[name] ?? const SizedBox(),
                  ),
                ),
            ],
          ),
        ),
      );
      await settleApp(tester);
    }

    Finder on(String phone, Finder what) =>
        find.descendant(of: find.byKey(ValueKey(phone)), matching: what);
    void everyPhoneShows(String text) {
      for (final phone in users.keys) {
        expect(on(phone, find.text(text)), findsOneWidget, reason: phone);
      }
    }

    // 1. Đạt đăng sản phẩm, cả ba cùng mở phiên đó.
    await openPhones({}); // đăng nhập
    final id = await FirestoreAuctionService(
      db: db,
    ).createAuction(sampleAuction());
    await openPhones({
      for (final phone in users.keys) phone: AuctionDetailScreen(auctionId: id),
    });
    everyPhoneShows('Chưa có lượt đặt giá nào');
    expect(on('dat', find.text('Chủ phiên không thể đặt giá')), findsOneWidget);

    // 2. Bình đặt nhanh: máy Chi và máy Đạt tự cập nhật.
    await tester.tap(on('binh', find.textContaining('Đặt nhanh')));
    await settleApp(tester);
    everyPhoneShows('Dẫn đầu: Bình');
    everyPhoneShows('Lịch sử đặt giá (1 lượt)');
    everyPhoneShows('Giá đặt tối thiểu: ${Formatters.currency(120000)}');

    // 3. Chi nhập giá thấp thì bị chặn, nhập đủ thì vượt Bình.
    final chiInput = on('chi', find.byType(TextFormField));
    final chiSubmit = on('chi', find.text('Đặt giá'));
    await tester.enterText(chiInput, '115000');
    await tester.tap(chiSubmit);
    await settleApp(tester);
    everyPhoneShows('Dẫn đầu: Bình');

    await tester.enterText(chiInput, '150000');
    await tester.tap(chiSubmit);
    await settleApp(tester);
    everyPhoneShows('Dẫn đầu: Chi');
    everyPhoneShows('Lịch sử đặt giá (2 lượt)');

    // 4. Hết giờ: phiên tự đóng, mọi máy thấy người thắng, nút bị khóa.
    await db.collection('auctions').doc(id).update({
      'endTime': Timestamp.fromDate(DateTime.now()),
    });
    await tester.pump(const Duration(seconds: 1));
    await settleApp(tester);
    expect((await readAuction(db, id))['status'], AuctionStatus.ended);
    everyPhoneShows('Người thắng: Chi');
    final quickBid = tester.widget<ElevatedButton>(
      on(
        'binh',
        find.ancestor(
          of: find.textContaining('Đặt nhanh'),
          matching: find.byWidgetPredicate((w) => w is ElevatedButton),
        ),
      ),
    );
    expect(quickBid.enabled, isFalse);

    // 5. Các màn hồ sơ đọc đúng kết quả đó.
    await openPhones(const {
      'dat': MyAuctionsScreen(),
      'binh': MyBidsScreen(),
      'chi': MyBidsScreen(),
    });
    expect(on('dat', find.textContaining('Người thắng: Chi')), findsOneWidget);
    expect(on('binh', find.text('Thua')), findsOneWidget);
    expect(on('chi', find.text('Thắng')), findsOneWidget);
  });
}
