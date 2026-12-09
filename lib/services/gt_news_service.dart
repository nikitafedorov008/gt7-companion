import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gt_news.dart';

/// The public listing endpoint used by gran-turismo.com's News page.
class GtNewsService {
  GtNewsService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<GtNewsSnapshot> fetch(String language) async {
    try {
      return await _fetch(language == 'ru' ? 'ru' : 'en');
    } catch (_) {
      if (language != 'ru') rethrow;
      return _fetch('en');
    }
  }

  Future<GtNewsSnapshot> _fetch(String language) async {
    final locale = language == 'ru' ? 'ru' : 'us';
    final response = await _client
        .get(Uri.https('www.gran-turismo.com', '/$locale/news/api/list/'))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('News HTTP ${response.statusCode}');
    }
    return GtNewsSnapshot(
      items: parse(utf8.decode(response.bodyBytes)),
      language: language,
      fetchedAt: DateTime.now(),
    );
  }

  static List<GtNewsItem> parse(String source) {
    final rows = jsonDecode(source);
    if (rows is! List) {
      throw const FormatException('News listing format changed');
    }
    final byUrl = <Uri, GtNewsItem>{};
    for (final row in rows) {
      try {
        final item = GtNewsItem.fromJson(Map<String, dynamic>.from(row as Map));
        byUrl.putIfAbsent(item.url, () => item);
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    final items = byUrl.values.toList()
      ..sort((a, b) => b.published.compareTo(a.published));
    if (items.isEmpty) throw const FormatException('No valid news items');
    return items.take(3).toList(growable: false);
  }

  void dispose() => _client.close();
}
