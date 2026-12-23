import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/features/profile/models/my_bid_summary.dart';
import 'package:dau_gia_app/features/profile/profile_validators.dart';
import 'package:dau_gia_app/features/profile/services/account_service.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/models/bid_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final end = DateTime(2026, 12, 20, 20);
  final beforeEnd = end.subtract(const Duration(hours: 1));
  final afterEnd = end.add(const Duration(minutes: 1));

  AuctionModel auction({
    String? highest,
    String status = AuctionStatus.active,
  }) {
    return AuctionModel(
      id: 'a1',
      title: 'Đồng hồ',
      description: '',
      category: 'Khác',
      startingPrice: 100000,
      currentPrice: 150000,
      bidIncrement: 10000,
      sellerId: 'seller',
      sellerName: 'Người bán',
      startTime: DateTime(2026, 12, 19),
      endTime: end,
      highestBidderId: highest,
      bidCount: highest == null ? 0 : 3,
      status: status,
    );
  }

  group('MyBidStatus', () {
    test('đang diễn ra: dẫn đầu / bị vượt', () {
      expect(
        MyBidStatus.of(auction(highest: 'me'), 'me', beforeEnd),
        MyBidStatus.leading,
      );
      expect(
        MyBidStatus.of(auction(highest: 'other'), 'me', beforeEnd),
        MyBidStatus.outbid,
      );
    });

    test('hết giờ (dù chưa ai đóng phiên): thắng / thua', () {
      expect(
        MyBidStatus.of(auction(highest: 'me'), 'me', afterEnd),
        MyBidStatus.won,
      );
      expect(
        MyBidStatus.of(auction(highest: 'other'), 'me', afterEnd),
        MyBidStatus.lost,
      );
      expect(
        MyBidStatus.of(
          auction(highest: 'me', status: AuctionStatus.ended),
          'me',
          beforeEnd,
        ),
        MyBidStatus.won,
      );
    });

    test('phiên bị hủy', () {
      expect(
        MyBidStatus.of(
          auction(status: AuctionStatus.cancelled),
          'me',
          beforeEnd,
        ),
        MyBidStatus.cancelled,
      );
    });
  });

  test('MyBidSummary.group gom theo phiên, giá cao nhất, mới nhất trước', () {
    BidModel bid(String auctionId, int amount, int hour) => BidModel(
      id: '$auctionId-$amount',
      auctionId: auctionId,
      bidderId: 'me',
      bidderName: 'Tôi',
      amount: amount,
      createdAt: DateTime(2026, 12, 19, hour),
    );
    final result = MyBidSummary.group([
      bid('x', 100, 8),
      bid('y', 500, 9),
      bid('x', 300, 10),
      bid('x', 200, 7),
    ]);

    expect(result.map((e) => e.auctionId), ['x', 'y']);
    expect(result.first.myHighestAmount, 300);
    expect(result.first.bidCount, 3);
    expect(result.first.lastBidAt, DateTime(2026, 12, 19, 10));
  });

  group('ProfileValidators', () {
    test('SĐT không bắt buộc nhưng phải hợp lệ nếu nhập', () {
      expect(ProfileValidators.optionalPhone(''), isNull);
      expect(ProfileValidators.optionalPhone('0912345678'), isNull);
      expect(ProfileValidators.optionalPhone('12345'), isNotNull);
    });

    test('URL ảnh phải là http/https', () {
      expect(ProfileValidators.avatarUrl('https://a.com/x.jpg'), isNull);
      expect(ProfileValidators.avatarUrl('ftp://a.com/x.jpg'), isNotNull);
      expect(ProfileValidators.avatarUrl('abc'), isNotNull);
      expect(ProfileValidators.avatarUrl(''), isNotNull);
    });

    test('mật khẩu mới >= 8 ký tự và khác mật khẩu cũ', () {
      expect(ProfileValidators.newPassword('12345678', 'old12345'), isNull);
      expect(ProfileValidators.newPassword('123', 'old12345'), isNotNull);
      expect(ProfileValidators.newPassword('old12345', 'old12345'), isNotNull);
    });

    test('địa chỉ tối đa 200 ký tự', () {
      expect(ProfileValidators.address('a' * 200), isNull);
      expect(ProfileValidators.address('a' * 201), isNotNull);
    });
  });

  test('dịch lỗi đổi mật khẩu sang tiếng Việt', () {
    expect(translateAccountError('invalid-credential'), contains('không đúng'));
    expect(translateAccountError('weak-password'), contains('yếu'));
    expect(translateAccountError('abc'), contains('abc'));
  });
}
