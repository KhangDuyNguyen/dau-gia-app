import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/features/profile/screens/edit_profile_screen.dart';
import 'package:dau_gia_app/features/profile/screens/my_auctions_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth.dart';
import 'support/test_phone.dart';

/// Đăng nhập xong mới mở [screen] (màn hình đọc uid ngay khi mở).
Future<void> _open(
  WidgetTester tester,
  FakeFirebaseFirestore db,
  Widget screen,
) async {
  useTallScreen(tester);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final user = FakeUser(uid: 'me', email: 'hoang@example.com');
  for (final home in [const SizedBox(), screen]) {
    await tester.pumpWidget(
      TestPhone(db: db, prefs: prefs, user: user, home: home),
    );
    await settleApp(tester);
  }
}

void main() {
  testWidgets('sửa hồ sơ: nhập lại số đúng thì chữ báo lỗi mất ngay', (
    tester,
  ) async {
    final db = FakeFirebaseFirestore();
    await db.collection(FirestoreCollections.users).doc('me').set({
      'displayName': 'Hoàng',
      'email': 'hoang@example.com',
    });
    await _open(tester, db, const EditProfileScreen());

    final phone = find.widgetWithText(TextFormField, 'Số điện thoại');
    await tester.enterText(phone, '123');
    await tester.tap(find.text('Lưu thay đổi'));
    await settleApp(tester);
    expect(find.text('Số điện thoại không hợp lệ'), findsOneWidget);
    final saved = await db
        .collection(FirestoreCollections.users)
        .doc('me')
        .get();
    expect(saved.data()!['phoneNumber'], isNull, reason: 'nhập sai không lưu');

    await tester.enterText(phone, '0912345678');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Số điện thoại không hợp lệ'), findsNothing);
  });

  testWidgets('phiên của tôi: phiên đã hủy không ghi là đã kết thúc', (
    tester,
  ) async {
    final db = FakeFirebaseFirestore();
    await seedAuction(
      db,
      sampleAuction(status: AuctionStatus.cancelled).copyWith(sellerId: 'me'),
    );
    await _open(tester, db, const MyAuctionsScreen());

    expect(find.textContaining('Dự kiến kết thúc'), findsOneWidget);
    expect(find.textContaining('Kết thúc lúc'), findsNothing);
  });
}
