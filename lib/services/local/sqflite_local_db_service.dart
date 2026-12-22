import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../local_db_service.dart';

/// Cài đặt LocalDbService bằng sqflite. Phụ trách: Hoàng.
///
/// File `dau_gia.db` gồm 2 bảng `favorites` và `recent_views`, khóa chính
/// `auctionId`. Test truyền [factory] = `databaseFactoryFfi` và
/// [path] = `inMemoryDatabasePath` để chạy trên máy tính.
class SqfliteLocalDbService implements LocalDbService {
  SqfliteLocalDbService({this._factory, this._path});

  static const String fileName = 'dau_gia.db';
  static const int _version = 1;

  final DatabaseFactory? _factory;
  final String? _path;
  Database? _db;

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('Chưa gọi LocalDbService.init()');
    }
    return db;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final factory = _factory ?? databaseFactory;
    final path = _path ?? p.join(await factory.getDatabasesPath(), fileName);
    _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(version: _version, onCreate: _onCreate),
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    for (final table in [LocalDbTables.favorites, LocalDbTables.recentViews]) {
      await db.execute('''
        CREATE TABLE $table (
          auctionId TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          imageUrl TEXT,
          currentPrice INTEGER NOT NULL,
          endTime INTEGER NOT NULL,
          savedAt INTEGER NOT NULL
        )
      ''');
    }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // ---------- Yêu thích ----------

  @override
  Future<void> addFavorite(LocalAuctionItem item) async {
    await _database.insert(
      LocalDbTables.favorites,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<bool> updateFavorite(LocalAuctionItem item) async {
    final values = item.toMap()
      ..remove('auctionId')
      ..remove('savedAt');
    final count = await _database.update(
      LocalDbTables.favorites,
      values,
      where: 'auctionId = ?',
      whereArgs: [item.auctionId],
    );
    return count > 0;
  }

  @override
  Future<void> removeFavorite(String auctionId) async {
    await _database.delete(
      LocalDbTables.favorites,
      where: 'auctionId = ?',
      whereArgs: [auctionId],
    );
  }

  @override
  Future<bool> isFavorite(String auctionId) async {
    final rows = await _database.query(
      LocalDbTables.favorites,
      columns: ['auctionId'],
      where: 'auctionId = ?',
      whereArgs: [auctionId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<List<LocalAuctionItem>> getFavorites() async {
    final rows = await _database.query(
      LocalDbTables.favorites,
      orderBy: 'savedAt DESC',
    );
    return rows.map(LocalAuctionItem.fromMap).toList();
  }

  @override
  Future<void> clearFavorites() async {
    await _database.delete(LocalDbTables.favorites);
  }

  // ---------- Đã xem gần đây ----------

  @override
  Future<void> addRecentlyViewed(LocalAuctionItem item) async {
    final db = _database;
    await db.transaction((txn) async {
      await txn.insert(
        LocalDbTables.recentViews,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // Chỉ giữ các phiên xem gần nhất.
      await txn.rawDelete(
        'DELETE FROM ${LocalDbTables.recentViews} WHERE auctionId NOT IN '
        '(SELECT auctionId FROM ${LocalDbTables.recentViews} '
        'ORDER BY savedAt DESC LIMIT ?)',
        [LocalDbService.maxRecentViews],
      );
    });
  }

  @override
  Future<List<LocalAuctionItem>> getRecentlyViewed({int limit = 20}) async {
    final rows = await _database.query(
      LocalDbTables.recentViews,
      orderBy: 'savedAt DESC',
      limit: limit,
    );
    return rows.map(LocalAuctionItem.fromMap).toList();
  }

  @override
  Future<void> removeRecentlyViewed(String auctionId) async {
    await _database.delete(
      LocalDbTables.recentViews,
      where: 'auctionId = ?',
      whereArgs: [auctionId],
    );
  }

  @override
  Future<void> clearRecentlyViewed() async {
    await _database.delete(LocalDbTables.recentViews);
  }
}
