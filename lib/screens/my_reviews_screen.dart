import 'package:flutter/material.dart';
import 'package:popcornhub/services/profile_storage.dart';
import 'package:popcornhub/repositories/reviews_repository.dart';
import 'package:popcornhub/models/user_review.dart';
import 'package:popcornhub/screens/movie_detail_screen.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  final _storage = ProfileStorage();
  final _repo = ReviewsRepository();
  List<UserReview> _reviews = [];
  bool _loading = true;
  String? _profileId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _profileId = await _storage.getSelectedProfileId();
    setState(() => _loading = true);
    if (_profileId == null) {
      setState(() {
        _reviews = [];
        _loading = false;
      });
      return;
    }
    final list = await _repo.getReviewsForProfile(_profileId!);
    setState(() {
      _reviews = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Reviews')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _reviews.isEmpty
              ? const Center(child: Text('No reviews yet. Rate movies from their detail page.'))
              : ListView.builder(
                  itemCount: _reviews.length,
                  itemBuilder: (context, i) {
                    final r = _reviews[i];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text('${r.rating}'),
                      ),
                      title: Text(r.title ?? 'Movie ${r.movieId}'),
                      subtitle: Text(
                        r.comment ?? '${r.rating} stars',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.star, color: Colors.amber),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailScreen(movieId: r.movieId),
                          ),
                        ).then((_) => _load());
                      },
                    );
                  },
                ),
    );
  }
}
