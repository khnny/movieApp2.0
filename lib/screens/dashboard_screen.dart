import 'package:flutter/material.dart';
import 'package:popcornhub/theme/app_theme.dart';
import 'package:popcornhub/screens/downloads_and_discussion_screen.dart';
import 'package:popcornhub/screens/home_screen.dart';
import 'package:popcornhub/screens/me_vip_screens.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onSignOut;
  const DashboardScreen({super.key, this.onSignOut});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const DownloadsAndDiscussionScreen(),
      const _WatchTogetherPlaceholder(),
      const VIPCenterScreen(),
      MeTabScreen(onSignOut: widget.onSignOut),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primaryRed,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Suggestions'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Watch Together'),
          BottomNavigationBarItem(icon: Icon(Icons.workspace_premium), label: 'VIP'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
      ),
    );
  }
}

class _WatchTogetherPlaceholder extends StatelessWidget {
  const _WatchTogetherPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watch Together')),
      body: const Center(child: Text('Watch Together coming soon!')),
    );
  }
}
