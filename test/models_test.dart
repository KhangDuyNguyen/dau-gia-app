import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/models/bid_model.dart';
import 'package:dau_gia_app/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final end = DateTime(2026, 12, 31, 20);

  test('AuctionModel toMap/fromMap giữ nguyên dữ liệu', () {
    final a = AuctionModel(
      id: 'a1',
      title: 'Đồng hồ Cổ',
      description: 'mô tả',
      category: 'Đồ sưu tầm',
      startingPrice: 100000,
      currentPrice: 150000,
      bidIncrement: 10000,
      sellerId: 'u1',
      sellerName: 'Khang',
      startTime: DateTime(2026, 12, 16),
      endTime: end,
      bidCount: 2,
    );
    final map = a.toMap();
    expect(map['titleLower'], 'đồng hồ cổ');

    final b = AuctionModel.fromMap(map, 'a1');
    expect(b.title, a.title);
    expect(b.currentPrice, 150000);
    expect(b.endTime, end);
    expect(b.status, AuctionStatus.active);
    expect(b.minNextBid, 160000);
    expect(b.isEndedAt(end), isTrue);
    expect(b.isEndedAt(end.subtract(const Duration(seconds: 1))), isFalse);
  });

  test('BidModel và UserModel toMap/fromMap', () {
    final bid = BidModel(
      id: 'b1',
      auctionId: 'a1',
      bidderId: 'u2',
      bidderName: 'Dương',
      amount: 160000,
      createdAt: end,
    );
    final bid2 = BidModel.fromMap(bid.toMap(), 'b1');
    expect(bid2.amount, 160000);
    expect(bid2.createdAt, end);

    const user = UserModel(uid: 'u1', displayName: 'Hoàng', email: 'h@x.vn');
    final user2 = UserModel.fromMap(user.toMap(), 'u1');
    expect(user2.displayName, 'Hoàng');
    expect(user2.email, 'h@x.vn');
  });
}
