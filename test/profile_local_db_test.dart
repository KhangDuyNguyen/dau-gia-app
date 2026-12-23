import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/providers/favorites_provider.dart';
import 'package:dau_gia_app/services/local/sqflite_local_db_service.dart';
import 'package:dau_gia_app/services/local_db_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

LocalAuctionItem item(String id, {int price = 100000, int savedMinute = 0}) {
  return LocalAuctionItem(
    auctionId: id,
    title: 'Phiên $id',
    currentPrice: price,
    endTime: DateTime(2026, 12, 31, 20),
    savedAt: DateTime(2026, 12, 19, 10, savedMinute),
  );
}

AuctionModel auction(String id, {int price = 100000}) {
  return AuctionModel(
    id: id,
    title: 'Đồng hồ $id',
    description: '',
    category: AppConstants.categories.first,
    startingPrice: 50000,
    currentPrice: price,
    bidIncrement: 10000,
    sellerId: 'seller',
    sellerName: 'Người bán',
    startTime: DateTime(2026, 12, 19),
    endTime: DateTime(2026, 12, 31),
  );
}

void main() {
  sqfliteFfiInit();
  late SqfliteLocalDbService db;

  setUp(() async {
    db = SqfliteLocalDbService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    await db.init();
  });

  tearDown(() => db.close());

  group('favorites', () {
    test('thêm, đọc, kiểm tra, xóa', () async {
      await db.addFavorite(item('a', savedMinute: 1));
      await db.addFavorite(item('b', savedMinute: 2));

      expect(await db.isFavorite('a'), isTrue);
      expect(await db.isFavorite('x'), isFalse);
      // Mới thêm trước.
      expect((await db.getFavorites()).map((e) => e.auctionId), ['b', 'a']);

      await db.removeFavorite('a');
      expect(await db.isFavorite('a'), isFalse);
      expect((await db.getFavorites()).length, 1);

      await db.clearFavorites();
      expect(await db.getFavorites(), isEmpty);
    });

    test('updateFavorite đổi giá nhưng giữ savedAt', () async {
      await db.addFavorite(item('a', price: 100000, savedMinute: 5));
      final ok = await db.updateFavorite(item('a', price: 250000));
      final saved = (await db.getFavorites()).single;

      expect(ok, isTrue);
      expect(saved.currentPrice, 250000);
      expect(saved.savedAt, DateTime(2026, 12, 19, 10, 5));
      expect(await db.updateFavorite(item('khong-co')), isFalse);
    });

    test('thêm trùng không tạo 2 dòng', () async {
      await db.addFavorite(item('a'));
      await db.addFavorite(item('a', price: 1));
      expect((await db.getFavorites()).length, 1);
    });
  });

  group('recent_views', () {
    test('ghi đè khi xem lại, mới xem trước, xóa từng dòng', () async {
      await db.addRecentlyViewed(item('a', savedMinute: 1));
      await db.addRecentlyViewed(item('b', savedMinute: 2));
      await db.addRecentlyViewed(item('a', savedMinute: 3));

      final list = await db.getRecentlyViewed();
      expect(list.map((e) => e.auctionId), ['a', 'b']);

      await db.removeRecentlyViewed('a');
      expect((await db.getRecentlyViewed()).map((e) => e.auctionId), ['b']);

      await db.clearRecentlyViewed();
      expect(await db.getRecentlyViewed(), isEmpty);
    });

    test('chỉ giữ ${LocalDbService.maxRecentViews} phiên gần nhất', () async {
      for (var i = 0; i < LocalDbService.maxRecentViews + 5; i++) {
        await db.addRecentlyViewed(
          LocalAuctionItem(
            auctionId: 'p$i',
            title: 'p$i',
            currentPrice: 1,
            endTime: DateTime(2027),
            savedAt: DateTime(2026, 12, 19).add(Duration(minutes: i)),
          ),
        );
      }
      final list = await db.getRecentlyViewed(limit: 1000);
      expect(list.length, LocalDbService.maxRecentViews);
      expect(list.first.auctionId, 'p${LocalDbService.maxRecentViews + 4}');
      expect(list.any((e) => e.auctionId == 'p0'), isFalse);
    });
  });

  group('FavoritesProvider', () {
    test('toggle, recordView cập nhật giá trong yêu thích', () async {
      final provider = FavoritesProvider(db);
      await provider.load();
      expect(provider.isFavorite('a'), isFalse);

      expect(await provider.toggleFavorite(auction('a')), isTrue);
      expect(provider.isFavorite('a'), isTrue);

      await provider.recordView(auction('a', price: 300000));
      expect(provider.recent.single.auctionId, 'a');
      expect(provider.favorites.single.currentPrice, 300000);

      expect(await provider.toggleFavorite(auction('a')), isFalse);
      expect(provider.favorites, isEmpty);
    });
  });
}
