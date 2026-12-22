/// Hợp đồng cho dữ liệu cục bộ bằng sqflite: danh sách yêu thích và
/// đã xem gần đây. Phụ trách: Hoàng (feature/hoang-profile).
///
/// Hai bảng: [LocalDbTables.favorites] và [LocalDbTables.recentViews], cột
/// giống [LocalAuctionItem.toMap], khóa chính `auctionId`.
abstract class LocalDbService {
  /// Số phiên "đã xem gần đây" tối đa được giữ lại.
  static const int maxRecentViews = 50;

  /// Mở/tạo database. Gọi một lần lúc khởi động app.
  Future<void> init();

  // ---------- Yêu thích ----------

  /// Thêm (hoặc ghi đè nếu đã có) một phiên vào yêu thích.
  Future<void> addFavorite(LocalAuctionItem item);

  /// Cập nhật bản lưu (tên, ảnh, giá, giờ kết thúc) của phiên đã yêu thích,
  /// giữ nguyên `savedAt`. Trả về false nếu phiên chưa được yêu thích.
  Future<bool> updateFavorite(LocalAuctionItem item);
  Future<void> removeFavorite(String auctionId);
  Future<bool> isFavorite(String auctionId);

  /// Mới thêm trước.
  Future<List<LocalAuctionItem>> getFavorites();
  Future<void> clearFavorites();

  // ---------- Đã xem gần đây ----------

  /// Lưu phiên vừa xem (ghi đè nếu đã có, cập nhật savedAt). Chỉ giữ
  /// [maxRecentViews] phiên mới nhất.
  Future<void> addRecentlyViewed(LocalAuctionItem item);

  /// Mới xem trước.
  Future<List<LocalAuctionItem>> getRecentlyViewed({int limit = 20});
  Future<void> removeRecentlyViewed(String auctionId);
  Future<void> clearRecentlyViewed();
}

/// Tên bảng sqflite.
class LocalDbTables {
  LocalDbTables._();

  static const String favorites = 'favorites';
  static const String recentViews = 'recent_views';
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
