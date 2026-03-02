import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:popcornhub/theme/app_theme.dart';
import 'package:popcornhub/api/movie_api.dart';
import 'package:popcornhub/widgets/poster_card.dart';
import 'package:popcornhub/widgets/logo_widget.dart';
import 'package:popcornhub/screens/movie_detail_screen.dart';
import 'package:popcornhub/screens/downloads_discussion.dart';
import 'package:popcornhub/services/profile_storage.dart';
import 'package:popcornhub/repositories/watch_history_repository.dart';
import 'package:popcornhub/models/watch_history_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _filterIndex = 0; // 0: ALL, 1: Top picks, 2: Upcoming
  List<dynamic> _topPicks = [];
  List<dynamic> _upcoming = [];
  List<dynamic> _all = [];
  List<WatchHistoryItem> _continueWatching = [];
  bool _loading = true;
  String? _profileId;
  final _profileStorage = ProfileStorage();
  final _watchHistoryRepo = WatchHistoryRepository();

  static const _categories = ['Home', 'Anime', 'K-Drama', 'Movie', 'Horror'];
  static const _genreIds = [0, 16, 18, 0, 27]; // 0 = use filter, 16=Animation, 18=Drama, 27=Horror

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _profileId = await _profileStorage.getSelectedProfileId();
    setState(() => _loading = true);
    final api = Provider.of<MovieApi>(context, listen: false);
    try {
      final results = await Future.wait([
        api.fetchPopularMovies(),
        api.fetchTrendingMovies(),
        api.fetchUpcomingMovies(),
        _profileId != null ? _watchHistoryRepo.getWatchHistory(_profileId!) : Future.value(<WatchHistoryItem>[]),
      ]);
      _all = results[0];
      _topPicks = results[1];
      _upcoming = results[2];
      _continueWatching = results[3] as List<WatchHistoryItem>;
    } catch (_) {
      _all = [];
      _topPicks = [];
      _upcoming = [];
      _continueWatching = [];
    }
    setState(() => _loading = false);
  }

  List<dynamic> get _currentList {
    if (_filterIndex == 1) return _topPicks;
    if (_filterIndex == 2) return _upcoming;
    return _all;
  }

  Future<void> _loadCategory(int index) async {
    setState(() => _loading = true);
    final api = Provider.of<MovieApi>(context, listen: false);
    try {
      if (_genreIds[index] == 0) {
        _all = await api.fetchPopularMovies();
      } else {
        _all = await api.fetchMoviesByGenre(_genreIds[index]);
      }
    } catch (_) {
      _all = [];
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            title: const Text('PopcornHub'),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const _SearchScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.forum),
                tooltip: 'Discussion Group',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DiscussionGroupScreen()),
                  );
                },
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primaryRed,
              labelColor: AppColors.primaryRed,
              unselectedLabelColor: Colors.grey,
              tabs: _categories.map((c) => Tab(text: c)).toList(),
              onTap: (i) {
                if (_genreIds[i] != 0) _loadCategory(i);
              },
            ),
          ),
        ],
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      const Center(child: LogoWidget(size: 80)),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'ALL',
                              selected: _filterIndex == 0,
                              onTap: () => setState(() => _filterIndex = 0),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Top picks',
                              selected: _filterIndex == 1,
                              onTap: () => setState(() => _filterIndex = 1),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Upcoming',
                              selected: _filterIndex == 2,
                              onTap: () => setState(() => _filterIndex = 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionTitle(title: _filterIndex == 0 ? 'New releases' : (_filterIndex == 1 ? 'Top picks' : 'Upcoming')),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: _currentList.length,
                          itemBuilder: (context, i) {
                            final m = _currentList[i];
                            return PosterCard(
                              movie: m,
                              onTap: () => _openMovie(m['id']),
                              width: 120,
                            );
                          },
                        ),
                      ),
                      if (_continueWatching.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const _SectionTitle(title: 'Continue Watching'),
                        SizedBox(
                          height: 200,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: _continueWatching.length,
                            itemBuilder: (context, i) {
                              final item = _continueWatching[i];
                              final m = {
                                'id': item.movieId,
                                'title': item.title ?? 'Movie',
                                'poster_path': item.posterPath,
                                'vote_average': null,
                              };
                              return PosterCard(
                                movie: m,
                                onTap: () => _openMovie(item.movieId),
                                width: 120,
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  void _openMovie(int movieId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovieDetailScreen(movieId: movieId),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryRed : AppColors.darkCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: selected ? FontWeight.w600 : null,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _SearchScreen extends StatefulWidget {
  const _SearchScreen();

  @override
  State<_SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<_SearchScreen> {
  List<dynamic> movies = [];
  bool loading = false;
  final _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() => movies = []);
      return;
    }
    setState(() => loading = true);
    final api = Provider.of<MovieApi>(context, listen: false);
    try {
      movies = await api.searchMovies(query);
    } catch (_) {
      movies = [];
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _queryController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search movies...',
            border: InputBorder.none,
          ),
          onSubmitted: _search,
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : movies.isEmpty
              ? Center(
                  child: Text(
                    _queryController.text.isEmpty ? 'Type to search' : 'No results',
                    style: TextStyle(color: Colors.grey.shade400),
                  ),
                )
              : ListView.builder(
                  itemCount: movies.length,
                  itemBuilder: (context, i) {
                    final m = movies[i];
                    return ListTile(
                      leading: m['poster_path'] != null
                          ? Image.network(
                              'https://image.tmdb.org/t/p/w92${m['poster_path']}',
                              width: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.movie),
                      title: Text(m['title'] ?? ''),
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailScreen(movieId: m['id']),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
