class WatchHistoryItem {
  final int? id;
  final String profileId;
  final int movieId;
  final String? title;
  final String? posterPath;
  final int lastStopTimeSec;
  final int durationSec;
  final DateTime updatedAt;

  const WatchHistoryItem({
    this.id,
    required this.profileId,
    required this.movieId,
    this.title,
    this.posterPath,
    required this.lastStopTimeSec,
    required this.durationSec,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'profile_id': profileId,
        'movie_id': movieId,
        'title': title,
        'poster_path': posterPath,
        'last_stop_time_sec': lastStopTimeSec,
        'duration_sec': durationSec,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  factory WatchHistoryItem.fromMap(Map<String, dynamic> map) {
    return WatchHistoryItem(
      id: map['id'] as int?,
      profileId: map['profile_id'] as String,
      movieId: map['movie_id'] as int,
      title: map['title'] as String?,
      posterPath: map['poster_path'] as String?,
      lastStopTimeSec: map['last_stop_time_sec'] as int,
      durationSec: map['duration_sec'] as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }
}
