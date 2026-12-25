import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/core/utils/formatters.dart';
import 'package:dau_gia_app/core/widgets/home_shell.dart';
import 'package:dau_gia_app/features/auction/screens/auction_detail_screen.dart';
import 'package:dau_gia_app/features/auth/screens/login_screen.dart';
import 'package:dau_gia_app/services/firebase/firebase_auth_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_firebase_auth.dart';
import 'support/test_phone.dart';

/// Luồng chính của đồ án trên 3 "máy" dùng chung dữ liệu, mỗi máy chạy cả app
/// từ màn Đăng nhập và chỉ được bấm nút như người dùng: Đạt đăng ký rồi đăng
/// bán, Bình (email) và Chi (SĐT) đặt giá qua lại, hết giờ thì phiên tự đóng.
/// Đi qua code của cả bốn module auth, auction, bidding và profile.
void main() {
  testWidgets('3 máy: đăng nhập → đăng bán → đặt giá → kết thúc', (
    tester,
  ) async {
    useTallScreen(tester, width: 1260);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = FakeFirebaseFirestore();
    final accounts = {
      'dat': FakeFirebaseAuth(),
      'binh': FakeFirebaseAuth()
        ..addAccount(
          'binh',
          email: 'binh@gmail.com',
          displayName: 'Bình',
        ).emailVerified = true,
      'chi': FakeFirebaseAuth(),
    };

    /// Đủ lâu cho hiệu ứng chuyển trang. Không dùng pumpAndSettle vì đồng hồ
    /// đếm ngược chạy liên tục.
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Finder on(String phone, Finder what) =>
        find.descendant(of: find.byKey(ValueKey(phone)), matching: what);
    Future<void> tap(String phone, Finder what) async {
      await tester.tap(on(phone, what));
      await settle();
    }

    Future<void> type(String phone, String label, String text) => tester
        .enterText(on(phone, find.widgetWithText(TextFormField, label)), text);
    void shows(String phone, String text) =>
        expect(on(phone, find.text(text)), findsOneWidget, reason: phone);
    void everyPhoneShows(String text) {
      for (final phone in accounts.keys) {
        shows(phone, text);
      }
    }

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            for (final MapEntry(key: phone, value: auth) in accounts.entries)
              Expanded(
                child: TestPhone(
                  key: ValueKey(phone),
                  db: db,
                  prefs: prefs,
                  auth: FirebaseAuthService(auth: auth, db: db),
                ),
              ),
          ],
        ),
      ),
    );
    await settle();

    // 1. Đăng nhập bằng cả ba cách.
    await tap('dat', find.text('Chưa có tài khoản? Đăng ký'));
    await type('dat', 'Họ và tên', 'Đạt');
    await type('dat', 'Email', 'dat@gmail.com');
    await type('dat', 'Mật khẩu (ít nhất 8 ký tự)', '12345678');
    await type('dat', 'Nhập lại mật khẩu', '12345678');
    await tap('dat', find.widgetWithText(FilledButton, 'Đăng ký'));
    shows('dat', 'Xác minh email của bạn');
    (accounts['dat']!.currentUser! as FakeAccount).emailVerified = true;
    await tap('dat', find.text('Tôi đã xác minh'));

    await type('binh', 'Email', 'binh@gmail.com');
    await type('binh', 'Mật khẩu', '12345678');
    await tap('binh', find.widgetWithText(FilledButton, 'Đăng nhập'));

    await tap('chi', find.text('Đăng nhập bằng số điện thoại (OTP)'));
    await type('chi', 'Số điện thoại (vd: 0912345678)', '0912345678');
    await tap('chi', find.text('Gửi mã OTP'));
    await tester.enterText(on('chi', find.byType(TextFormField)), '123456');
    await tap('chi', find.text('Xác nhận'));

    for (final phone in accounts.keys) {
      expect(on(phone, find.byType(HomeShell)), findsOneWidget, reason: phone);
    }

    // 2. Đạt đăng bán qua form; hai máy kia tự hiện sản phẩm mới.
    await tap('dat', find.text('Đăng sản phẩm'));
    await type('dat', 'Tên sản phẩm *', 'Đồng hồ cổ');
    await type('dat', 'Mô tả *', 'Đồng hồ quả lắc, còn chạy tốt');
    await tap('dat', find.byType(DropdownButtonFormField<String>));
    await tap('dat', find.text('Đồ sưu tầm').last);
    await type('dat', 'Giá khởi điểm (₫) *', '100000');
    await tap('dat', find.text('+1 giờ'));
    await tap('dat', find.widgetWithText(FilledButton, 'Đăng sản phẩm'));
    expect(on('dat', find.byType(AuctionDetailScreen)), findsOneWidget);
    shows('dat', 'Chủ phiên không thể đặt giá');

    await tap('binh', find.text('Đồng hồ cổ'));
    await tap('chi', find.text('Đồng hồ cổ'));
    everyPhoneShows('Chưa có lượt đặt giá nào');
    shows('binh', 'Người bán');
    shows('binh', 'Đạt');

    // 3. Bình đặt nhanh: máy Chi và máy Đạt tự cập nhật.
    await tap('binh', find.textContaining('Đặt nhanh'));
    everyPhoneShows('Dẫn đầu: Bình');
    everyPhoneShows('Lịch sử đặt giá (1 lượt)');
    everyPhoneShows('Giá đặt tối thiểu: ${Formatters.currency(120000)}');

    // Chi nhập giá thấp thì bị chặn, nhập đủ thì vượt Bình. Chi đăng nhập
    // bằng SĐT nên tên chỉ lộ 3 số cuối.
    final chiInput = on('chi', find.byType(TextFormField));
    await tester.enterText(chiInput, '115000');
    await tap('chi', find.text('Đặt giá'));
    everyPhoneShows('Dẫn đầu: Bình');
    await tester.enterText(chiInput, '150000');
    await tap('chi', find.text('Đặt giá'));
    everyPhoneShows('Dẫn đầu: Người dùng 678');
    everyPhoneShows('Lịch sử đặt giá (2 lượt)');

    // 4. Hết giờ: phiên tự đóng, mọi máy thấy người thắng, nút bị khóa.
    final auction = (await db.collection('auctions').get()).docs.single;
    await auction.reference.update({
      'endTime': Timestamp.fromDate(DateTime.now()),
    });
    await tester.pump(const Duration(seconds: 1));
    await settle();
    expect((await readAuction(db, auction.id))['status'], AuctionStatus.ended);
    everyPhoneShows('Người thắng: Người dùng 678');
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

    // 5. Quay lại trang chủ thì phiên đã rời danh sách; tab Hồ sơ của từng
    // người ghi đúng kết quả.
    for (final phone in accounts.keys) {
      await tap(phone, find.byType(BackButton));
      expect(on(phone, find.text('Đồng hồ cổ')), findsNothing, reason: phone);
      await tap(phone, find.text('Hồ sơ'));
    }
    await tap('dat', find.text('Phiên đấu giá của tôi'));
    shows('dat', 'Người thắng: Người dùng 678');
    await tap('binh', find.text('Lịch sử đặt giá của tôi'));
    shows('binh', 'Thua');
    await tap('chi', find.text('Lịch sử đặt giá của tôi'));
    shows('chi', 'Thắng');

    // 6. Đăng xuất thì về màn Đăng nhập.
    await tap('chi', find.byType(BackButton));
    await tap('chi', find.text('Đăng xuất'));
    await tap('chi', find.widgetWithText(FilledButton, 'Đăng xuất'));
    expect(on('chi', find.byType(LoginScreen)), findsOneWidget);
    expect(accounts['chi']!.currentUser, isNull);
  });
}
