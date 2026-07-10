import 'package:flutter/material.dart';

import '../models/news_article.dart';

class BeritaDetailPage extends StatelessWidget {
  const BeritaDetailPage({super.key, required this.article});

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Berita')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetaPill(
                      icon: Icons.category_rounded,
                      label: article.section,
                    ),
                    _MetaPill(
                      icon: Icons.calendar_month_rounded,
                      label: article.formattedDate,
                    ),
                    _MetaPill(
                      icon: Icons.schedule_rounded,
                      label: '${article.readingMinutes} menit baca',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  article.headline,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        article.author,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionBlock(title: 'Ringkasan', child: Text(article.summary)),
          const SizedBox(height: 12),
          _SectionBlock(
            title: 'Isi Berita',
            child: SelectableText(
              article.body,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.55,
                color: const Color(0xFF1E293B),
              ),
            ),
          ),
          if (article.articleUri.isNotEmpty || article.pdfUri.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SourceBlock(article: article),
          ],
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF0F766E)),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({required this.title, required this.child});

  final String title;
  final Widget child;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _SourceBlock extends StatelessWidget {
  const _SourceBlock({required this.article});

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    return _SectionBlock(
      title: 'Sumber',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.articleUri.isNotEmpty) ...[
            Text(
              'Artikel HTML',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            SelectableText(article.articleUri),
          ],
          if (article.articleUri.isNotEmpty && article.pdfUri.isNotEmpty)
            const SizedBox(height: 12),
          if (article.pdfUri.isNotEmpty) ...[
            Text(
              'Artikel PDF',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            SelectableText(article.pdfUri),
          ],
        ],
      ),
    );
  }
}
