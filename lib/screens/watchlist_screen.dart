import 'package:flutter/material.dart';
import 'package:popcornhub/services/profile_storage.dart';
import 'package:popcornhub/repositories/watchlist_repository.dart';
import 'package:popcornhub/models/watchlist_item.dart';
import 'package:popcornhub/screens/movie_detail_screen.dart';
import 'package:popcornhub/api/api_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  final _storage = ProfileStorage();
  final _repo = WatchlistRepository();
  List<WatchlistItem> _items = [];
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
        _items = [];
        _loading = false;
      });
      return;
    }
    final list = await _repo.getWatchlist(_profileId!);
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My List')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('Your watchlist is empty. Add movies from their detail page.'))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return ListTile(
                      leading: item.posterPath != null
                          ? CachedNetworkImage(
                              imageUrl: '${ApiConstants.imageBaseUrl}${item.posterPath}',
                              width: 50,
                              height: 75,
                              fit: BoxFit.cover,
                            )
                          : const SizedBox(
                              width: 50,
                              height: 75,
                              child: Icon(Icons.movie),
                            ),
                      title: Text(item.title ?? 'Movie ${item.movieId}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailScreen(movieId: item.movieId),
                          ),
                        ).then((_) => _load());
                      },
                    );
                  },
                ),
    );
  }
}
