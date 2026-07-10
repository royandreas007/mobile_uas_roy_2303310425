import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/news_article.dart';

class NewsService {
  static final Uri _endpoint = Uri.parse(
    'https://fakenews.squirro.com/news/sport',
  );

  Future<List<NewsArticle>> fetchSportNews() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);

    try {
      final request = await client
          .getUrl(_endpoint)
          .timeout(const Duration(seconds: 12));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );

      if (response.statusCode != HttpStatus.ok) {
        throw NewsServiceException(
          'Server mengembalikan status ${response.statusCode}.',
        );
      }

      final payload = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(payload);
      final rawNews = decoded is Map<String, dynamic>
          ? decoded['news']
          : decoded;

      if (rawNews is! List) {
        throw const NewsServiceException('Format data berita tidak dikenali.');
      }

      final articles = rawNews
          .whereType<Map<String, dynamic>>()
          .map(NewsArticle.fromJson)
          .toList();

      articles.sort((a, b) {
        final left = a.publishedAt;
        final right = b.publishedAt;
        if (left == null || right == null) {
          return b.id.compareTo(a.id);
        }
        return right.compareTo(left);
      });

      return articles;
    } on SocketException catch (error) {
      throw NewsServiceException(
        'Tidak dapat terhubung ke API berita. Periksa koneksi internet.',
        error,
      );
    } on TimeoutException catch (error) {
      throw NewsServiceException(
        'Koneksi ke API berita terlalu lama. Coba muat ulang.',
        error,
      );
    } on FormatException catch (error) {
      throw NewsServiceException('Data dari API tidak dapat dibaca.', error);
    } finally {
      client.close(force: true);
    }
  }
}

class NewsServiceException implements Exception {
  const NewsServiceException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
