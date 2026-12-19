import 'firestore_converters.dart';

/// Một lượt đặt giá, lưu ở `auctions/{auctionId}/bids/{id}`. Không sửa/xóa.
class BidModel {
  const BidModel({
    required this.id,
    required this.auctionId,
    required this.bidderId,
    required this.bidderName,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String auctionId;
  final String bidderId;
  final String bidderName;
  final int amount;
  final DateTime createdAt;

  factory BidModel.fromMap(Map<String, dynamic> map, String id) {
    return BidModel(
      id: id,
      auctionId: map['auctionId'] as String? ?? '',
      bidderId: map['bidderId'] as String? ?? '',
      bidderName: map['bidderName'] as String? ?? '',
      amount: toInt(map['amount']),
      createdAt: toDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'auctionId': auctionId,
      'bidderId': bidderId,
      'bidderName': bidderName,
      'amount': amount,
      'createdAt': toTimestamp(createdAt),
    };
  }
}
