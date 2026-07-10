import 'package:flutter/material.dart';

import '../models/news_article.dart';
import '../widgets/news_article_card.dart';
import '../widgets/news_state_views.dart';
import 'berita_detail_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.newsFuture,
    required this.onRefresh,
  });

  final Future<List<NewsArticle>> newsFuture;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NewsArticle>>(
      future: newsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const NewsLoadingView(
            message: 'Mengambil 5 berita terbaru...',
          );
        }

        if (snapshot.hasError) {
          return NewsErrorView(error: snapshot.error, onRetry: onRefresh);
        }

        final articles = snapshot.data ?? const <NewsArticle>[];
        if (articles.isEmpty) {
          return NewsEmptyView(onRefresh: onRefresh);
        }

        final featuredArticles = articles.take(5).toList();

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              _HomeSummary(totalNews: articles.length),
              const SizedBox(height: 18),
              Text(
                '5 Berita Pilihan',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              for (final (index, article) in featuredArticles.indexed) ...[
                NewsArticleCard(
                  article: article,
                  index: index,
                  prominent: index == 0,
                  onTap: () => _openDetail(context, article),
                ),
                if (index != featuredArticles.length - 1)
                  const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, NewsArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BeritaDetailPage(article: article),
      ),
    );
  }
}

class _HomeSummary extends StatelessWidget {
  const _HomeSummary({required this.totalNews});

  final int totalNews;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF155E75)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F0F172A),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.sports_soccer_rounded,
              color: colorScheme.secondaryContainer,
              size: 34,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sport News API',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$totalNews berita tersedia dari fakenews.squirro.com',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
