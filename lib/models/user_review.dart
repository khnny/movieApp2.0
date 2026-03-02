class UserReview {
  final int? id;
  final String profileId;
  final int movieId;
  final String? title;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  const UserReview({
    this.id,
    required this.profileId,
    required this.movieId,
    this.title,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'profile_id': profileId,
        'movie_id': movieId,
        'title': title,
        'rating': rating,
        'comment': comment,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory UserReview.fromMap(Map<String, dynamic> map) {
    return UserReview(
      id: map['id'] as int?,
      profileId: map['profile_id'] as String,
      movieId: map['movie_id'] as int,
      title: map['title'] as String?,
      rating: map['rating'] as int,
      comment: map['comment'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
