import 'package:popcornhub/database/app_database.dart';
import 'package:popcornhub/models/watchlist_item.dart';

class WatchlistRepository {
  Future<List<WatchlistItem>> getWatchlist(String profileId) async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      'watchlist',
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'added_at DESC',
    );
    return maps.map((m) => WatchlistItem.fromMap(m)).toList();
  }

  Future<bool> isInWatchlist(String profileId, int movieId) async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      'watchlist',
      where: 'profile_id = ? AND movie_id = ?',
      whereArgs: [profileId, movieId],
    );
    return maps.isNotEmpty;
  }

  Future<void> addToWatchlist(WatchlistItem item) async {
    final db = await AppDatabase.database;
    await db.insert('watchlist', item.toMap());
  }

  Future<void> removeFromWatchlist(String profileId, int movieId) async {
    final db = await AppDatabase.database;
    await db.delete(
      'watchlist',
      where: 'profile_id = ? AND movie_id = ?',
      whereArgs: [profileId, movieId],
    );
  }
}
