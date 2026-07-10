class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.headline,
    required this.summary,
    required this.body,
    required this.author,
    required this.section,
    required this.date,
    required this.articleUri,
    required this.pdfUri,
    required this.publishedAt,
  });

  final int id;
  final String headline;
  final String summary;
  final String body;
  final String author;
  final String section;
  final String date;
  final String articleUri;
  final String pdfUri;
  final DateTime? publishedAt;

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    final body = _cleanText(json['body']);
    final summary = _cleanText(json['abstract']);

    return NewsArticle(
      id: _readId(json['id']),
      headline: _cleanText(json['headline']).ifEmpty('Tanpa judul'),
      summary: summary.ifEmpty(_shorten(body, 150)),
      body: body.ifEmpty(summary).ifEmpty('Isi berita belum tersedia.'),
      author: _cleanText(json['author']).ifEmpty('Redaksi Sport'),
      section: _cleanText(json['section']).ifEmpty('Sport'),
      date: _cleanText(json['date']),
      articleUri: _cleanText(json['article_uri']),
      pdfUri: _cleanText(json['pdf_uri']).ifEmpty(_cleanText(json['pfd_uri'])),
      publishedAt: DateTime.tryParse(_cleanText(json['date'])),
    );
  }

  String get formattedDate {
    final value = publishedAt;
    if (value == null) {
      return date.ifEmpty('Tanggal tidak tersedia');
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${value.day} ${months[value.month - 1]} ${value.year}';
  }

  int get readingMinutes {
    final words = body.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    final minutes = (words.length / 210).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  static int _readId(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? -1;
  }

  static String _cleanText(Object? value) {
    var result = (value ?? '').toString();
    result = result
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
    result = result.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final codePoint = int.tryParse(match.group(1) ?? '');
      if (codePoint == null) {
        return match.group(0) ?? '';
      }
      return String.fromCharCode(codePoint);
    });
    result = result.replaceAll(RegExp(r'[ \t]+'), ' ');
    result = result.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return result.trim();
  }

  static String _shorten(String value, int maxLength) {
    if (value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength).trim()}...';
  }
}

extension _EmptyStringFallback on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
