import 'package:flutter/foundation.dart';

import '../models/auction_model.dart';
import '../services/local_db_service.dart';

/// Yêu thích + đã xem gần đây (sqflite) cho UI. Phụ trách: Hoàng.
///
/// Giữ bản sao trong bộ nhớ để nút tim trên mọi thẻ sản phẩm đổi trạng thái
/// ngay khi bấm, không phải đọc lại database cho từng thẻ.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._db);

  final LocalDbService _db;

  List<LocalAuctionItem> _favorites = const [];
  List<LocalAuctionItem> _recent = const [];
  Set<String> _favoriteIds = const {};
  bool _loaded = false;

  List<LocalAuctionItem> get favorites => _favorites;
  List<LocalAuctionItem> get recent => _recent;
  bool get loaded => _loaded;

  bool isFavorite(String auctionId) => _favoriteIds.contains(auctionId);

  /// Đọc lại cả hai bảng từ database.
  Future<void> load() async {
    final favorites = await _db.getFavorites();
    final recent = await _db.getRecentlyViewed(
      limit: LocalDbService.maxRecentViews,
    );
    _favorites = favorites;
    _recent = recent;
    _favoriteIds = {for (final f in favorites) f.auctionId};
    _loaded = true;
    notifyListeners();
  }

  /// Bấm nút tim. Trả về trạng thái mới (true = đã yêu thích).
  Future<bool> toggleFavorite(AuctionModel auction) async {
    if (isFavorite(auction.id)) {
      await removeFavorite(auction.id);
      return false;
    }
    await _db.addFavorite(itemFromAuction(auction, DateTime.now()));
    await load();
    return true;
  }

  Future<void> removeFavorite(String auctionId) async {
    await _db.removeFavorite(auctionId);
    await load();
  }

  /// Thêm lại phiên vừa xóa (nút "Hoàn tác" trên SnackBar).
  Future<void> restoreFavorite(LocalAuctionItem item) async {
    await _db.addFavorite(item);
    await load();
  }

  Future<void> clearFavorites() async {
    await _db.clearFavorites();
    await load();
  }

  /// Gọi khi mở màn hình chi tiết: lưu vào "đã xem gần đây" và cập nhật giá
  /// mới nhất cho bản lưu trong yêu thích (nếu có).
  Future<void> recordView(AuctionModel auction) async {
    final item = itemFromAuction(auction, DateTime.now());
    await _db.addRecentlyViewed(item);
    if (isFavorite(auction.id)) await _db.updateFavorite(item);
    await load();
  }

  Future<void> removeRecent(String auctionId) async {
    await _db.removeRecentlyViewed(auctionId);
    await load();
  }

  Future<void> clearRecent() async {
    await _db.clearRecentlyViewed();
    await load();
  }

  /// Bản tóm tắt để lưu cục bộ (không lưu ảnh base64 cho DB nhẹ).
  static LocalAuctionItem itemFromAuction(AuctionModel a, DateTime savedAt) {
    return LocalAuctionItem(
      auctionId: a.id,
      title: a.title,
      imageUrl: a.imageUrl,
      currentPrice: a.currentPrice,
      endTime: a.endTime,
      savedAt: savedAt,
    );
  }
}
