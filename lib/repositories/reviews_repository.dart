import 'package:sqflite/sqflite.dart';
import 'package:popcornhub/database/app_database.dart';
import 'package:popcornhub/models/user_review.dart';

class ReviewsRepository {
  Future<List<UserReview>> getReviewsForProfile(String profileId) async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      'reviews',
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => UserReview.fromMap(m)).toList();
  }

  Future<UserReview?> getReviewForMovie(String profileId, int movieId) async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      'reviews',
      where: 'profile_id = ? AND movie_id = ?',
      whereArgs: [profileId, movieId],
    );
    if (maps.isEmpty) return null;
    return UserReview.fromMap(maps.first);
  }

  Future<void> saveReview(UserReview review) async {
    final db = await AppDatabase.database;
    await db.insert(
      'reviews',
      review.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteReview(String profileId, int movieId) async {
    final db = await AppDatabase.database;
    await db.delete(
      'reviews',
      where: 'profile_id = ? AND movie_id = ?',
      whereArgs: [profileId, movieId],
    );
  }
}
