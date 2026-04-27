import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CnaArticle {
  final String title;
  final String link;
  final String description;
  final DateTime publishedAt;
  final String? imageUrl;

  const CnaArticle({
    required this.title,
    required this.link,
    required this.description,
    required this.publishedAt,
    this.imageUrl,
  });
}

class CnaNewsService {
  static const String _rssUrl =
      'https://www.channelnewsasia.com/api/v1/rss-outbound-feed?_format=xml';

  Future<CnaArticle?> fetchRandomTodayArticle() async {
    final response = await http.get(Uri.parse(_rssUrl));
    if (response.statusCode != 200) {
      throw Exception('Failed to load CNA feed (${response.statusCode})');
    }

    final xml = response.body;
    final items = _parseItems(xml);
    if (items.isEmpty) return null;

    final today = _toSingaporeTime(DateTime.now());
    final todayArticles = items
        .where((article) => _isSameDateInSingapore(article.publishedAt, today))
        .toList();

    final random = Random();
    if (todayArticles.isNotEmpty) {
      return todayArticles[random.nextInt(todayArticles.length)];
    }

    // Fallback for timezone/feed edge-cases: return a recent article instead of empty.
    final recentCutoff = DateTime.now().subtract(const Duration(days: 2));
    final recentArticles = items
        .where((article) => article.publishedAt.isAfter(recentCutoff))
        .toList();

    if (recentArticles.isNotEmpty) {
      return recentArticles[random.nextInt(recentArticles.length)];
    }

    return items[random.nextInt(items.length)];
  }

  List<CnaArticle> _parseItems(String xml) {
    final itemMatches = RegExp(r'<item>([\s\S]*?)</item>').allMatches(xml);
    final articles = <CnaArticle>[];

    for (final match in itemMatches) {
      final item = match.group(1) ?? '';
      final title = _decodeHtmlEntities(
        _extractTag(item, 'title') ?? 'Untitled',
      );
      final link = _extractTag(item, 'link');
      final description = _decodeHtmlEntities(
        _extractTag(item, 'description') ?? '',
      );
      final pubDateRaw = _extractTag(item, 'pubDate');
      final imageUrl = _extractThumbnailUrl(item);

      if (link == null) continue;

      final publishedAt = pubDateRaw == null
          ? DateTime.now()
          : (_parsePubDate(pubDateRaw) ?? DateTime.now());

      articles.add(
        CnaArticle(
          title: title,
          link: link.trim(),
          description: description.trim(),
          publishedAt: publishedAt,
          imageUrl: imageUrl,
        ),
      );
    }

    return articles;
  }

  String? _extractTag(String xml, String tag) {
    final pattern = RegExp('<$tag>([\\s\\S]*?)</$tag>');
    final value = pattern.firstMatch(xml)?.group(1)?.trim();
    if (value == null) return null;
    if (value.startsWith('<![CDATA[') && value.endsWith(']]>')) {
      return value.substring(9, value.length - 3).trim();
    }
    return value;
  }

  String? _extractThumbnailUrl(String xml) {
    final thumbnailMatch = RegExp(
      r'<media:thumbnail[^>]*url="([^"]+)"',
    ).firstMatch(xml);
    return thumbnailMatch?.group(1);
  }

  DateTime? _parsePubDate(String value) {
    try {
      // Example: Sun, 26 Apr 2026 13:14:46 +0800
      final formatter = DateFormat('EEE, dd MMM yyyy HH:mm:ss Z', 'en_US');
      return formatter.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }

  DateTime _toSingaporeTime(DateTime value) {
    return value.toUtc().add(const Duration(hours: 8));
  }

  bool _isSameDateInSingapore(DateTime a, DateTime b) {
    final aSg = _toSingaporeTime(a);
    final bSg = _toSingaporeTime(b);

    return aSg.year == bSg.year && aSg.month == bSg.month && aSg.day == bSg.day;
  }

  String _decodeHtmlEntities(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}

final cnaRandomTodayArticleProvider = FutureProvider<CnaArticle?>((ref) async {
  final service = CnaNewsService();
  return service.fetchRandomTodayArticle();
});
