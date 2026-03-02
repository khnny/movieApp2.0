class WatchlistItem {
  final int? id;
  final String profileId;
  final int movieId;
  final String? title;
  final String? posterPath;
  final DateTime addedAt;

  const WatchlistItem({
    this.id,
    required this.profileId,
    required this.movieId,
    this.title,
    this.posterPath,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'profile_id': profileId,
        'movie_id': movieId,
        'title': title,
        'poster_path': posterPath,
        'added_at': addedAt.millisecondsSinceEpoch,
      };

  factory WatchlistItem.fromMap(Map<String, dynamic> map) {
    return WatchlistItem(
      id: map['id'] as int?,
      profileId: map['profile_id'] as String,
      movieId: map['movie_id'] as int,
      title: map['title'] as String?,
      posterPath: map['poster_path'] as String?,
      addedAt: DateTime.fromMillisecondsSinceEpoch(map['added_at'] as int),
    );
  }
}
