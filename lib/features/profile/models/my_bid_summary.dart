import '../../../models/auction_model.dart';
import '../../../models/bid_model.dart';

/// Trạng thái của người dùng trong một phiên đã tham gia đặt giá.
enum MyBidStatus {
  leading('Đang dẫn đầu'),
  outbid('Bị vượt giá'),
  won('Thắng'),
  lost('Thua'),
  cancelled('Phiên đã hủy');

  const MyBidStatus(this.label);
  final String label;

  /// Suy ra trạng thái từ phiên (realtime) và uid người xem.
  static MyBidStatus of(AuctionModel auction, String uid, DateTime now) {
    if (auction.isCancelled) return MyBidStatus.cancelled;
    final isHighest = auction.highestBidderId == uid;
    if (auction.isEndedAt(now)) {
      return isHighest ? MyBidStatus.won : MyBidStatus.lost;
    }
    return isHighest ? MyBidStatus.leading : MyBidStatus.outbid;
  }
}

/// Tóm tắt các lượt đặt giá của tôi trong MỘT phiên.
class MyBidSummary {
  const MyBidSummary({
    required this.auctionId,
    required this.myHighestAmount,
    required this.bidCount,
    required this.lastBidAt,
  });

  final String auctionId;
  final int myHighestAmount;
  final int bidCount;
  final DateTime lastBidAt;

  /// Gom các bid (của một người) theo phiên, phiên đặt gần nhất trước.
  static List<MyBidSummary> group(Iterable<BidModel> bids) {
    final byAuction = <String, MyBidSummary>{};
    for (final b in bids) {
      final old = byAuction[b.auctionId];
      byAuction[b.auctionId] = old == null
          ? MyBidSummary(
              auctionId: b.auctionId,
              myHighestAmount: b.amount,
              bidCount: 1,
              lastBidAt: b.createdAt,
            )
          : MyBidSummary(
              auctionId: b.auctionId,
              myHighestAmount: b.amount > old.myHighestAmount
                  ? b.amount
                  : old.myHighestAmount,
              bidCount: old.bidCount + 1,
              lastBidAt: b.createdAt.isAfter(old.lastBidAt)
                  ? b.createdAt
                  : old.lastBidAt,
            );
    }
    return byAuction.values.toList()
      ..sort((a, b) => b.lastBidAt.compareTo(a.lastBidAt));
  }
}
