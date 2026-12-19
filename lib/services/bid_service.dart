import '../models/bid_model.dart';

/// Hợp đồng cho đặt giá realtime. Phụ trách: Dương (feature/duong-bidding).
abstract class BidService {
  /// Đặt giá bằng Firestore transaction:
  ///  1. Đọc auction trong transaction.
  ///  2. Ném [BidException] nếu phiên đã đóng/hết giờ, người đặt là chủ phiên,
  ///     hoặc [amount] < currentPrice + bidIncrement.
  ///  3. Ghi bid mới vào `auctions/{id}/bids` và cập nhật currentPrice,
  ///     highestBidderId, highestBidderName, bidCount (+1) của auction.
  Future<void> placeBid({
    required String auctionId,
    required int amount,
    required String bidderId,
    required String bidderName,
  });

  /// Lịch sử giá realtime, mới nhất trước.
  Stream<List<BidModel>> watchBids(String auctionId, {int limit = 50});

  /// Đóng phiên khi hết giờ (không có Cloud Functions nên client tự làm).
  /// Dùng transaction: chỉ đổi status -> ended nếu endTime đã qua và phiên
  /// chưa đóng. Trả về true nếu lần gọi này đã đóng phiên.
  Future<bool> closeAuctionIfExpired(String auctionId);
}

/// Lỗi nghiệp vụ khi đặt giá, message tiếng Việt để hiển thị.
class BidException implements Exception {
  const BidException(this.message);
  final String message;

  @override
  String toString() => message;
}
