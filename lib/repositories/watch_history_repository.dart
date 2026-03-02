import 'package:popcornhub/database/app_database.dart';
import 'package:popcornhub/models/watch_history_item.dart';

class WatchHistoryRepository {
  Future<List<WatchHistoryItem>> getWatchHistory(String profileId) async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      'watch_history',
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'updated_at DESC',
    );
    return maps.map((m) => WatchHistoryItem.fromMap(m)).toList();
  }

  Future<void> upsertWatchProgress(WatchHistoryItem item) async {
    final db = await AppDatabase.database;
    final existing = await db.query(
      'watch_history',
      where: 'profile_id = ? AND movie_id = ?',
      whereArgs: [item.profileId, item.movieId],
    );
    if (existing.isEmpty) {
      await db.insert('watch_history', item.toMap());
    } else {
      await db.update(
        'watch_history',
        {
          'title': item.title,
          'poster_path': item.posterPath,
          'last_stop_time_sec': item.lastStopTimeSec,
          'duration_sec': item.durationSec,
          'updated_at': item.updatedAt.millisecondsSinceEpoch,
        },
        where: 'profile_id = ? AND movie_id = ?',
        whereArgs: [item.profileId, item.movieId],
      );
    }
  }

  Future<void> removeFromHistory(String profileId, int movieId) async {
    final db = await AppDatabase.database;
    await db.delete(
      'watch_history',
      where: 'profile_id = ? AND movie_id = ?',
      whereArgs: [profileId, movieId],
    );
  }
}
