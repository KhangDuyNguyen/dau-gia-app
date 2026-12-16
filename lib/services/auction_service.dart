import '../models/auction_model.dart';

/// Hợp đồng cho phiên đấu giá. Phụ trách: Đạt (feature/dat-auction).
abstract class AuctionService {
  /// Danh sách phiên realtime (dùng `snapshots()`), lọc theo [filter].
  Stream<List<AuctionModel>> watchAuctions({AuctionFilter filter});

  /// Một phiên realtime (null nếu không tồn tại).
  Stream<AuctionModel?> watchAuction(String auctionId);

  /// Các phiên do [sellerId] tạo (màn hình "Đấu giá của tôi").
  Stream<List<AuctionModel>> watchAuctionsBySeller(String sellerId);

  /// Tạo phiên mới, trả về id. `currentPrice` = `startingPrice`, `bidCount` = 0.
  Future<String> createAuction(AuctionModel auction);

  /// Chủ phiên sửa thông tin mô tả (chỉ khi chưa có lượt đặt giá).
  Future<void> updateAuction(String auctionId, Map<String, dynamic> fields);

  /// Chủ phiên xóa phiên (chỉ khi chưa có lượt đặt giá).
  Future<void> deleteAuction(String auctionId);
}

enum AuctionSort { endingSoon, newest, priceLowToHigh, priceHighToLow }

/// Điều kiện tìm kiếm/lọc danh sách đấu giá.
class AuctionFilter {
  const AuctionFilter({
    this.keyword = '',
    this.category,
    this.status,
    this.minPrice,
    this.maxPrice,
    this.sort = AuctionSort.endingSoon,
  });

  final String keyword;
  final String? category;

  /// `AuctionStatus.active`, `AuctionStatus.ended` hoặc null = tất cả.
  final String? status;
  final int? minPrice;
  final int? maxPrice;
  final AuctionSort sort;

  AuctionFilter copyWith({
    String? keyword,
    String? category,
    String? status,
    int? minPrice,
    int? maxPrice,
    AuctionSort? sort,
  }) {
    return AuctionFilter(
      keyword: keyword ?? this.keyword,
      category: category ?? this.category,
      status: status ?? this.status,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sort: sort ?? this.sort,
    );
  }
}
