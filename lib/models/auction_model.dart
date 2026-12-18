import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

/// Phiên đấu giá, lưu ở `auctions/{id}`.
///
/// `currentPrice`, `highestBidderId`, `highestBidderName`, `bidCount` chỉ được
/// thay đổi trong transaction đặt giá (xem BidService và firestore.rules).
///
/// Tên trường Firestore: giá khởi điểm = `startingPrice`, bước giá =
/// `bidIncrement` (đã khớp với firestore.rules nên giữ nguyên; có getter
/// [startPrice], [minStep] cho dễ đọc).
///
/// `status`: `active` (đang diễn ra), `ended` (đã đóng), `cancelled` (chủ phiên
/// hủy khi chưa có ai đặt giá). Phiên `active` nhưng đã quá `endTime` vẫn được
/// coi là đã kết thúc — xem [effectiveStatusAt].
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

  /// Giá khởi điểm (tên khác của [startingPrice]).
  int get startPrice => startingPrice;

  /// Bước giá tối thiểu (tên khác của [bidIncrement]).
  int get minStep => bidIncrement;

  bool get isCancelled => status == AuctionStatus.cancelled;

  /// Đã có người đặt giá chưa.
  bool get hasBids => bidCount > 0 || highestBidderId != null;

  /// Phiên không còn nhận giá: đã đóng, đã hủy, hoặc đã quá giờ.
  bool isEndedAt(DateTime now) =>
      status != AuctionStatus.active || !now.isBefore(endTime);

  /// Trạng thái thực tế để hiển thị/lọc: phiên `active` đã quá giờ (chưa ai
  /// đóng) được tính là `ended`.
  String effectiveStatusAt(DateTime now) {
    if (status == AuctionStatus.active && !now.isBefore(endTime)) {
      return AuctionStatus.ended;
    }
    return status;
  }

  /// Thời gian còn lại (Duration.zero nếu đã hết giờ).
  Duration timeLeftAt(DateTime now) {
    final d = endTime.difference(now);
    return d.isNegative ? Duration.zero : d;
  }

  /// Chủ phiên chỉ được sửa/hủy khi phiên còn mở và chưa có ai đặt giá
  /// (khớp firestore.rules).
  bool canOwnerModify(String? uid, DateTime now) =>
      uid != null && uid == sellerId && !hasBids && !isEndedAt(now);

  /// Giá thấp nhất được phép đặt tiếp theo (luôn lớn hơn giá hiện tại,
  /// khớp với firestore.rules).
  int get minNextBid => currentPrice + bidIncrement;

  AuctionModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? imageUrl,
    String? imageBase64,
    bool clearImageUrl = false,
    bool clearImageBase64 = false,
    int? startingPrice,
    int? currentPrice,
    int? bidIncrement,
    String? sellerId,
    String? sellerName,
    DateTime? startTime,
    DateTime? endTime,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AuctionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      imageBase64: clearImageBase64 ? null : (imageBase64 ?? this.imageBase64),
      startingPrice: startingPrice ?? this.startingPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      bidIncrement: bidIncrement ?? this.bidIncrement,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      highestBidderId: highestBidderId,
      highestBidderName: highestBidderName,
      bidCount: bidCount,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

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
