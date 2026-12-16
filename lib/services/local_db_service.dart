/// Hợp đồng cho dữ liệu cục bộ bằng sqflite: danh sách yêu thích và
/// đã xem gần đây. Phụ trách: Hoàng (feature/hoang-profile).
abstract class LocalDbService {
  /// Mở/tạo database. Gọi một lần lúc khởi động app.
  Future<void> init();

  Future<void> addFavorite(LocalAuctionItem item);
  Future<void> removeFavorite(String auctionId);
  Future<bool> isFavorite(String auctionId);
  Future<List<LocalAuctionItem>> getFavorites();

  /// Lưu phiên vừa xem (ghi đè nếu đã có, cập nhật savedAt).
  Future<void> addRecentlyViewed(LocalAuctionItem item);
  Future<List<LocalAuctionItem>> getRecentlyViewed({int limit = 20});
  Future<void> clearRecentlyViewed();
}

/// Bản tóm tắt một phiên lưu cục bộ (không lưu ảnh base64 để DB nhẹ).
class LocalAuctionItem {
  const LocalAuctionItem({
    required this.auctionId,
    required this.title,
    required this.currentPrice,
    required this.endTime,
    required this.savedAt,
    this.imageUrl,
  });

  final String auctionId;
  final String title;
  final String? imageUrl;
  final int currentPrice;
  final DateTime endTime;
  final DateTime savedAt;

  factory LocalAuctionItem.fromMap(Map<String, Object?> map) {
    return LocalAuctionItem(
      auctionId: map['auctionId'] as String,
      title: map['title'] as String,
      imageUrl: map['imageUrl'] as String?,
      currentPrice: map['currentPrice'] as int,
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
      savedAt: DateTime.fromMillisecondsSinceEpoch(map['savedAt'] as int),
    );
  }

  /// sqflite chỉ lưu số/chuỗi nên DateTime lưu dạng millisecondsSinceEpoch.
  Map<String, Object?> toMap() {
    return {
      'auctionId': auctionId,
      'title': title,
      'imageUrl': imageUrl,
      'currentPrice': currentPrice,
      'endTime': endTime.millisecondsSinceEpoch,
      'savedAt': savedAt.millisecondsSinceEpoch,
    };
  }
}
