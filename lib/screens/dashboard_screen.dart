import 'package:flutter/material.dart';

import '../models/news_article.dart';
import '../services/news_service.dart';
import 'home_screen.dart';
import 'movies_list.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final NewsService _newsService = NewsService();
  late Future<List<NewsArticle>> _newsFuture;
  int _selectedIndex = 0;

  static const _titles = ['Home', 'Berita', 'Profil'];

  @override
  void initState() {
    super.initState();
    _newsFuture = _newsService.fetchSportNews();
  }

  Future<void> _refreshNews() async {
    final nextRequest = _newsService.fetchSportNews();
    setState(() {
      _newsFuture = nextRequest;
    });

    try {
      await nextRequest;
    } catch (_) {
      // Error state is rendered by the active page.
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(newsFuture: _newsFuture, onRefresh: _refreshNews),
      MoviesListPage(newsFuture: _newsFuture, onRefresh: _refreshNews),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          if (_selectedIndex != 2)
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _refreshNews,
              icon: const Icon(Icons.refresh_rounded),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'Berita',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
