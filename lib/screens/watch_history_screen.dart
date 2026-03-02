import 'package:flutter/material.dart';
import 'package:popcornhub/services/profile_storage.dart';
import 'package:popcornhub/repositories/watch_history_repository.dart';
import 'package:popcornhub/models/watch_history_item.dart';
import 'package:popcornhub/screens/movie_detail_screen.dart';
import 'package:popcornhub/api/api_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

class WatchHistoryScreen extends StatefulWidget {
  const WatchHistoryScreen({super.key});

  @override
  State<WatchHistoryScreen> createState() => _WatchHistoryScreenState();
}

class _WatchHistoryScreenState extends State<WatchHistoryScreen> {
  final _storage = ProfileStorage();
  final _repo = WatchHistoryRepository();
  List<WatchHistoryItem> _items = [];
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
    final list = await _repo.getWatchHistory(_profileId!);
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watch History')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No watch history. Add from a movie\'s detail page.'))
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
                      subtitle: Text('Resume at ${_formatTime(item.lastStopTimeSec)}'),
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
