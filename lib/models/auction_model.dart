import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

/// Phiên đấu giá, lưu ở `auctions/{id}`.
///
/// `currentPrice`, `highestBidderId`, `highestBidderName`, `bidCount` chỉ được
/// thay đổi trong transaction đặt giá (xem BidService và firestore.rules).
class AuctionModel {
  const AuctionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.startingPrice,
    required this.currentPrice,
    required this.bidIncrement,
    required this.sellerId,
    required this.sellerName,
    required this.startTime,
    required this.endTime,
    this.imageUrl,
    this.imageBase64,
    this.highestBidderId,
    this.highestBidderName,
    this.bidCount = 0,
    this.status = AuctionStatus.active,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String? imageUrl;
  final String? imageBase64;
  final int startingPrice;
  final int currentPrice;
  final int bidIncrement;
  final String sellerId;
  final String sellerName;
  final String? highestBidderId;
  final String? highestBidderName;
  final int bidCount;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Phiên đã kết thúc (đã đóng, hoặc đã quá giờ nhưng chưa ai đóng).
  bool isEndedAt(DateTime now) =>
      status == AuctionStatus.ended || !now.isBefore(endTime);

  /// Giá thấp nhất được phép đặt tiếp theo (luôn lớn hơn giá hiện tại,
  /// khớp với firestore.rules).
  int get minNextBid => currentPrice + bidIncrement;

  factory AuctionModel.fromMap(Map<String, dynamic> map, String id) {
    return AuctionModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      imageBase64: map['imageBase64'] as String?,
      startingPrice: toInt(map['startingPrice']),
      currentPrice: toInt(map['currentPrice']),
      bidIncrement: toInt(
        map['bidIncrement'],
        AppConstants.defaultBidIncrement,
      ),
      sellerId: map['sellerId'] as String? ?? '',
      sellerName: map['sellerName'] as String? ?? '',
      highestBidderId: map['highestBidderId'] as String?,
      highestBidderName: map['highestBidderName'] as String?,
      bidCount: toInt(map['bidCount']),
      startTime: toDateTime(map['startTime']) ?? DateTime.now(),
      endTime: toDateTime(map['endTime']) ?? DateTime.now(),
      status: map['status'] as String? ?? AuctionStatus.active,
      createdAt: toDateTime(map['createdAt']),
      updatedAt: toDateTime(map['updatedAt']),
    );
  }

  /// Không gồm `id` vì id chính là id của document.
  /// `titleLower` dùng cho tìm kiếm theo tiền tố.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'titleLower': title.toLowerCase(),
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'imageBase64': imageBase64,
      'startingPrice': startingPrice,
      'currentPrice': currentPrice,
      'bidIncrement': bidIncrement,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'highestBidderId': highestBidderId,
      'highestBidderName': highestBidderName,
      'bidCount': bidCount,
      'startTime': toTimestamp(startTime),
      'endTime': toTimestamp(endTime),
      'status': status,
      'createdAt': toTimestamp(createdAt),
      'updatedAt': toTimestamp(updatedAt),
    };
  }
}
