import 'package:flutter/material.dart';
import 'package:popcornhub/services/notification_service.dart';
import 'package:popcornhub/screens/downloads_discussion.dart';
import 'package:popcornhub/screens/watchlist_screen.dart';
import 'package:popcornhub/screens/watch_history_screen.dart';
import 'package:popcornhub/screens/my_reviews_screen.dart';

class VIPCenterScreen extends StatelessWidget {
  const VIPCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VIP Center')),
      body: const Center(child: Text('VIP features coming soon!')),
    );
  }
}

class MeTabScreen extends StatelessWidget {
  const MeTabScreen({super.key, this.onSignOut});
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Me')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.playlist_play),
            title: const Text('My List'),
            subtitle: const Text('Watchlist'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WatchlistScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Watch History'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WatchHistoryScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('My Reviews'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyReviewsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Downloads'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DownloadsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            subtitle: const Text('Daily reminder at 8 PM'),
            onTap: () async {
              final granted = await NotificationService().requestPermission();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      granted
                          ? 'Permission granted. Scheduling daily reminder at 8 PM.'
                          : 'Permission denied.',
                    ),
                  ),
                );
                if (granted) {
                  await NotificationService().scheduleDailyReminder();
                }
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign Out'),
            onTap: onSignOut,
          ),
        ],
      ),
    );
  }
}
