import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:popcornhub/theme/app_theme.dart';
import 'package:popcornhub/api/movie_api.dart';
import 'package:popcornhub/api/api_constants.dart';
import 'package:popcornhub/services/profile_storage.dart';
import 'package:popcornhub/repositories/watchlist_repository.dart';
import 'package:popcornhub/repositories/reviews_repository.dart';
import 'package:popcornhub/repositories/watch_history_repository.dart';
import 'package:popcornhub/models/watch_history_item.dart';
import 'package:popcornhub/models/watchlist_item.dart';
import 'package:popcornhub/models/user_review.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  final dynamic movieSummary;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.movieSummary,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  dynamic movie;
  List<dynamic> videos = [];
  List<dynamic> cast = [];
  dynamic watchProviders = {};
  bool isLoading = true;
  bool inWatchlist = false;
  UserReview? myReview;
  int? selectedRating;
  final _reviewController = TextEditingController();
  final _watchlistRepo = WatchlistRepository();
  final _reviewsRepo = ReviewsRepository();
  final _watchHistoryRepo = WatchHistoryRepository();
  final _profileStorage = ProfileStorage();
  String? _profileId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _profileId = await _profileStorage.getSelectedProfileId();
    final api = Provider.of<MovieApi>(context, listen: false);
    try {
      movie = await api.fetchMovieDetails(widget.movieId);
      final results = await Future.wait([
        api.fetchMovieVideos(widget.movieId),
        api.fetchMovieCredits(widget.movieId),
        api.fetchMovieWatchProviders(widget.movieId),
      ]);
      videos = results[0] as List<dynamic>;
      cast = results[1] as List<dynamic>;
      watchProviders = results[2] as dynamic;
      if (_profileId != null) {
        inWatchlist = await _watchlistRepo.isInWatchlist(_profileId!, widget.movieId);
        myReview = await _reviewsRepo.getReviewForMovie(_profileId!, widget.movieId);
        if (myReview != null) {
          selectedRating = myReview!.rating;
          _reviewController.text = myReview!.comment ?? '';
        }
      }
    } catch (_) {
      movie = null;
    }
    setState(() => isLoading = false);
  }

  String? _getTrailerYoutubeKey() {
    for (final v in videos) {
      if (v['type'] == 'Trailer' && v['site'] == 'YouTube' && v['key'] != null) {
        return v['key'] as String;
      }
    }
    return null;
  }

  Future<void> _playTrailer() async {
    final key = _getTrailerYoutubeKey();
    if (key == null) return;
    final uri = Uri.parse('https://www.youtube.com/watch?v=$key');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _toggleWatchlist() async {
    if (_profileId == null) return;
    final title = movie?['title'] as String?;
    final posterPath = movie?['poster_path'] as String?;
    if (inWatchlist) {
      await _watchlistRepo.removeFromWatchlist(_profileId!, widget.movieId);
    } else {
      await _watchlistRepo.addToWatchlist(WatchlistItem(
        profileId: _profileId!,
        movieId: widget.movieId,
        title: title,
        posterPath: posterPath,
        addedAt: DateTime.now(),
      ));
    }
    setState(() => inWatchlist = !inWatchlist);
  }

  Future<void> _saveReview() async {
    if (_profileId == null || selectedRating == null) return;
    await _reviewsRepo.saveReview(UserReview(
      profileId: _profileId!,
      movieId: widget.movieId,
      title: movie?['title'] as String?,
      rating: selectedRating!,
      comment: _reviewController.text.trim().isEmpty ? null : _reviewController.text.trim(),
      createdAt: DateTime.now(),
    ));
    myReview = await _reviewsRepo.getReviewForMovie(_profileId!, widget.movieId);
    setState(() {});
  }

  Future<void> _removeReview() async {
    if (_profileId == null) return;
    await _reviewsRepo.deleteReview(_profileId!, widget.movieId);
    myReview = null;
    selectedRating = null;
    _reviewController.clear();
    setState(() {});
  }

  Future<void> _addToContinueWatching() async {
    if (_profileId == null || movie == null) return;
    await _watchHistoryRepo.upsertWatchProgress(WatchHistoryItem(
      profileId: _profileId!,
      movieId: widget.movieId,
      title: movie!['title'] as String?,
      posterPath: movie!['poster_path'] as String?,
      lastStopTimeSec: 0,
      durationSec: 7200,
      updatedAt: DateTime.now(),
    ));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movie Details')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : movie == null
              ? const Center(child: Text('Failed to load movie details.'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (movie!['poster_path'] != null)
                        Center(
                          child: Image.network(
                            '${ApiConstants.imageBaseUrl}${movie!['poster_path']}',
                            height: 350,
                            fit: BoxFit.contain,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie!['title'] ?? '',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Release: ${movie!['release_date'] ?? 'N/A'} • Rating: ${movie!['vote_average'] ?? 'N/A'}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              movie!['overview'] ?? 'No description available.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 24),
                            if (_getTrailerYoutubeKey() != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: ElevatedButton.icon(
                                  onPressed: _playTrailer,
                                  icon: const Icon(Icons.play_circle_filled),
                                  label: const Text('Play Trailer'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryRed,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _profileId != null ? _toggleWatchlist : null,
                                  icon: Icon(inWatchlist ? Icons.check : Icons.add),
                                  label: Text(inWatchlist ? 'Remove from My List' : 'Add to My List'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryRed,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: _profileId != null ? _addToContinueWatching : null,
                                  icon: const Icon(Icons.play_circle_outline, size: 20),
                                  label: const Text('Continue Watching'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            if (cast.isNotEmpty) ...[
                              Text(
                                'Cast',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: cast.length > 15 ? 15 : cast.length,
                                  itemBuilder: (context, i) {
                                    final c = cast[i];
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 16),
                                      child: SizedBox(
                                        width: 80,
                                        child: Column(
                                          children: [
                                            CircleAvatar(
                                              radius: 28,
                                              backgroundColor: Colors.grey.shade700,
                                              backgroundImage: c['profile_path'] != null
                                                  ? NetworkImage(
                                                      '${ApiConstants.imageBaseUrl}${c['profile_path']}')
                                                  : null,
                                              child: c['profile_path'] == null
                                                  ? const Icon(Icons.person)
                                                  : null,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              c['name'] ?? '',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                            Text(
                                              c['character'] ?? '',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey.shade400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                            _buildWhereToWatch(),
                            const SizedBox(height: 24),
                            Text(
                              'Rate & Review',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(5, (i) {
                                final star = i + 1;
                                return IconButton(
                                  icon: Icon(
                                    (selectedRating ?? 0) >= star ? Icons.star : Icons.star_border,
                                    color: Colors.amber,
                                    size: 32,
                                  ),
                                  onPressed: _profileId != null
                                      ? () => setState(() => selectedRating = star)
                                      : null,
                                );
                              }),
                            ),
                            TextField(
                              controller: _reviewController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText: 'Your review (optional)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: (_profileId != null && selectedRating != null)
                                      ? _saveReview
                                      : null,
                                  child: const Text('Save Review'),
                                ),
                                if (myReview != null) ...[
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: _removeReview,
                                    child: const Text('Remove Review'),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildWhereToWatch() {
    final results = watchProviders is Map ? watchProviders as Map<String, dynamic> : {};
    const country = 'US';
    final countryData = results[country] as Map<String, dynamic>?;
    if (countryData == null) return const SizedBox.shrink();
    final flatrate = countryData['flatrate'] as List<dynamic>?;
    if (flatrate == null || flatrate.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Where to watch',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final p in flatrate)
              Chip(
                avatar: (p['logo_path'] != null)
                    ? CircleAvatar(
                        backgroundImage: NetworkImage(
                          'https://image.tmdb.org/t/p/w92${p['logo_path']}',
                        ),
                      )
                    : null,
                label: Text(p['provider_name'] ?? ''),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Powered by JustWatch',
          style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
