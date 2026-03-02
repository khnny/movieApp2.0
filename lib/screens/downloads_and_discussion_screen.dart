import 'package:flutter/material.dart';
import 'package:popcornhub/screens/downloads_discussion.dart';

class DownloadsAndDiscussionScreen extends StatefulWidget {
  const DownloadsAndDiscussionScreen({super.key});

  @override
  State<DownloadsAndDiscussionScreen> createState() =>
      _DownloadsAndDiscussionScreenState();
}

class _DownloadsAndDiscussionScreenState
    extends State<DownloadsAndDiscussionScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads & Discussion'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Downloads'),
            Tab(text: 'Discussion Group'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          DownloadsScreen(),
          DiscussionGroupScreen(),
        ],
      ),
    );
  }
}
