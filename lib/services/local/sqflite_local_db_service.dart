import '../local_db_service.dart';

/// Cài đặt LocalDbService bằng sqflite. Phụ trách: Hoàng.
///
/// Gợi ý: openDatabase(join(await getDatabasesPath(), 'dau_gia.db')) với 2 bảng
/// `favorites` và `recently_viewed`, cột giống LocalAuctionItem.toMap(),
/// khóa chính auctionId.
class SqfliteLocalDbService implements LocalDbService {
  @override
  Future<void> init() async {
    // TODO(hoang): mở database. Hiện để trống để app khởi động được.
  }

  @override
  Future<void> addFavorite(LocalAuctionItem item) {
    throw UnimplementedError('TODO(hoang): addFavorite');
  }

  @override
  Future<void> removeFavorite(String auctionId) {
    throw UnimplementedError('TODO(hoang): removeFavorite');
  }

  @override
  Future<bool> isFavorite(String auctionId) {
    throw UnimplementedError('TODO(hoang): isFavorite');
  }

  @override
  Future<List<LocalAuctionItem>> getFavorites() {
    throw UnimplementedError('TODO(hoang): getFavorites');
  }

  @override
  Future<void> addRecentlyViewed(LocalAuctionItem item) {
    throw UnimplementedError('TODO(hoang): addRecentlyViewed');
  }

  @override
  Future<List<LocalAuctionItem>> getRecentlyViewed({int limit = 20}) {
    throw UnimplementedError('TODO(hoang): getRecentlyViewed');
  }

  @override
  Future<void> clearRecentlyViewed() {
    throw UnimplementedError('TODO(hoang): clearRecentlyViewed');
  }
}
