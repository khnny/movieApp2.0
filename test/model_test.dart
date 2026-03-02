import 'package:flutter_test/flutter_test.dart';
import 'package:popcornhub/models/watchlist_item.dart';
import 'package:popcornhub/models/user_review.dart';
import 'package:popcornhub/models/profile_model.dart';

void main() {
  group('WatchlistItem', () {
    test('fromMap and toMap round-trip', () {
      final addedAt = DateTime(2025, 2, 22, 12, 0);
      final item = WatchlistItem(
        id: 1,
        profileId: 'p1',
        movieId: 42,
        title: 'Test Movie',
        posterPath: '/path.jpg',
        addedAt: addedAt,
      );
      final map = item.toMap();
      expect(map['profile_id'], 'p1');
      expect(map['movie_id'], 42);
      expect(map['title'], 'Test Movie');
      final restored = WatchlistItem.fromMap(map);
      expect(restored.profileId, item.profileId);
      expect(restored.movieId, item.movieId);
      expect(restored.title, item.title);
    });
  });

  group('UserReview', () {
    test('fromMap and toMap round-trip', () {
      final createdAt = DateTime(2025, 2, 22);
      final review = UserReview(
        id: 1,
        profileId: 'p1',
        movieId: 42,
        title: 'A Movie',
        rating: 5,
        comment: 'Great!',
        createdAt: createdAt,
      );
      final map = review.toMap();
      expect(map['rating'], 5);
      expect(map['comment'], 'Great!');
      final restored = UserReview.fromMap(map);
      expect(restored.rating, review.rating);
      expect(restored.comment, review.comment);
    });
  });

  group('ProfileModel', () {
    test('fromJson and toJson round-trip', () {
      const profile = ProfileModel(id: 'id1', name: 'User', isKid: false);
      final json = profile.toJson();
      expect(json['name'], 'User');
      final restored = ProfileModel.fromJson(json);
      expect(restored.name, profile.name);
      expect(restored.isKid, profile.isKid);
    });
  });
}
