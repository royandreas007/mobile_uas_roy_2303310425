import 'package:flutter/material.dart';

import '../models/news_article.dart';
import '../widgets/news_article_card.dart';
import '../widgets/news_state_views.dart';
import 'berita_detail_page.dart';

class MoviesListPage extends StatefulWidget {
  const MoviesListPage({
    super.key,
    required this.newsFuture,
    required this.onRefresh,
  });

  final Future<List<NewsArticle>> newsFuture;
  final Future<void> Function() onRefresh;

  @override
  State<MoviesListPage> createState() => _MoviesListPageState();
}

class _MoviesListPageState extends State<MoviesListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NewsArticle>>(
      future: widget.newsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const NewsLoadingView(message: 'Mengambil semua berita...');
        }

        if (snapshot.hasError) {
          return NewsErrorView(
            error: snapshot.error,
            onRetry: widget.onRefresh,
          );
        }

        final articles = snapshot.data ?? const <NewsArticle>[];
        if (articles.isEmpty) {
          return NewsEmptyView(onRefresh: widget.onRefresh);
        }

        final filteredArticles = articles.where(_matchesQuery).toList();

        return RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              _SearchField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value.trim().toLowerCase();
                  });
                },
                onClear: () {
                  _searchController.clear();
                  setState(() {
                    _query = '';
                  });
                },
              ),
              const SizedBox(height: 14),
              Text(
                '${filteredArticles.length} dari ${articles.length} berita',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (filteredArticles.isEmpty)
                _NoSearchResult(query: _searchController.text)
              else
                for (final (index, article) in filteredArticles.indexed) ...[
                  NewsArticleCard(
                    article: article,
                    index: index,
                    onTap: () => _openDetail(context, article),
                  ),
                  if (index != filteredArticles.length - 1)
                    const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }

  bool _matchesQuery(NewsArticle article) {
    if (_query.isEmpty) {
      return true;
    }

    return article.headline.toLowerCase().contains(_query) ||
        article.summary.toLowerCase().contains(_query) ||
        article.author.toLowerCase().contains(_query);
  }

  void _openDetail(BuildContext context, NewsArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BeritaDetailPage(article: article),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari berita olahraga...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Bersihkan pencarian',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
    );
  }
}

class _NoSearchResult extends StatelessWidget {
  const _NoSearchResult({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.manage_search_rounded,
            size: 42,
            color: Color(0xFF64748B),
          ),
          const SizedBox(height: 10),
          Text(
            'Tidak ada berita untuk "$query"',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
