// START_MODULE_CONTRACT
// PURPOSE: Native official news content, loading and reading within the app shell.
// SCOPE: Official news reader and media only.
// DEPENDS: M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// GtNewsService - Fetch official feed and articles.
// parseNewsArticle - Extract ordered editorial content.
// END_MODULE_MAP

import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;
import '../models/gt_news_article.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gt_news.dart';

/// The public listing endpoint used by gran-turismo.com's News page.
class GtNewsService {
  GtNewsService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<GtNewsSnapshot> fetch(String language, {int? page}) async {
    try {
      return await _fetch(language == 'ru' ? 'ru' : 'en', page: page);
    } catch (_) {
      if (language != 'ru') rethrow;
      return _fetch('en', page: page);
    }
  }

  Future<GtNewsSnapshot> fetchPage(String language, int page) {
    if (page < 0) throw ArgumentError.value(page, 'page');
    return fetch(language, page: page);
  }

  Future<GtNewsSnapshot> _fetch(String language, {int? page}) async {
    final locale = language == 'ru' ? 'ru' : 'us';
    final response = await _client
        .get(
          Uri.https(
            'www.gran-turismo.com',
            '/$locale/news/api/list/',
            page == null ? null : {'p': '$page'},
          ),
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('News HTTP ${response.statusCode}');
    }
    return GtNewsSnapshot(
      items: parse(
        utf8.decode(response.bodyBytes),
        limit: page == null ? 3 : null,
        allowEmpty: page != null,
      ),
      language: language,
      fetchedAt: DateTime.now(),
    );
  }

  static List<GtNewsItem> parse(
    String source, {
    int? limit = 3,
    bool allowEmpty = false,
  }) {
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
    if (items.isEmpty && (!allowEmpty || rows.isNotEmpty))
      throw const FormatException('No valid news items');
    return (limit == null ? items : items.take(limit)).toList(growable: false);
  }

  Future<GtNewsArticle> fetchArticle(Uri url) async {
    if (!GtNewsArticle.isArticle(url)) {
      throw const FormatException('Not an official news article');
    }
    var target = url;
    for (var redirects = 0; redirects <= 3; redirects++) {
      if (!GtNewsArticle.isArticle(target)) {
        throw const FormatException('Not an official news article');
      }
      final request = http.Request('GET', target)..followRedirects = false;
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if ([301, 302, 303, 307, 308].contains(response.statusCode)) {
        final next = GtNewsArticle.resolve(
          response.headers['location'],
          target,
        );
        if (next == null)
          throw const FormatException('Invalid article redirect');
        target = next;
        continue;
      }
      if (response.statusCode != 200) {
        throw StateError('Article HTTP ${response.statusCode}');
      }
      return parseNewsArticle(utf8.decode(response.bodyBytes), target);
    }
    throw const FormatException('Too many article redirects');
  }

  void dispose() => _client.close();
}

/// Extracts the editorial body, never site navigation or sharing controls.
GtNewsArticle parseNewsArticle(String html, Uri url) {
  final doc = html_parser.parse(html);
  final article =
      doc.querySelector('article.news-article') ?? doc.querySelector('article');
  final body =
      article?.querySelector('.txt-area, .article-body, .news-body') ??
      doc.querySelector('#contents-main .txt-area, .article-body');
  final title =
      (doc.querySelector('h1.article-title') ?? article?.querySelector('h1'))
          ?.text
          .trim();
  if (body == null || title == null || title.isEmpty) {
    throw const FormatException('Unsupported news article');
  }
  final blocks = <NewsBlock>[];
  Uri? resolve(String? raw) => GtNewsArticle.resolve(raw, url);
  List<NewsRun> inline(
    dom.Node node, {
    Uri? link,
    bool bold = false,
    bool italic = false,
  }) {
    if (node is dom.Text) {
      return [
        NewsRun(
          node.data.replaceAll(RegExp(r'\s+'), ' '),
          url: link,
          bold: bold,
          italic: italic,
        ),
      ];
    }
    if (node is! dom.Element ||
        ['script', 'style', 'noscript'].contains(node.localName)) {
      return [];
    }
    if (node.localName == 'br') return [const NewsRun('\n')];
    return [
      for (final child in node.nodes)
        ...inline(
          child,
          link: node.localName == 'a' ? resolve(node.attributes['href']) : link,
          bold: bold || ['strong', 'b'].contains(node.localName),
          italic: italic || ['em', 'i'].contains(node.localName),
        ),
    ];
  }

  NewsImage? picture(dom.Element element) {
    final img = element.localName == 'img'
        ? element
        : element.querySelector('img');
    if (img == null) return null;
    final src = resolve(img.attributes['src'] ?? img.attributes['data-src']);
    if (src == null) return null;
    final anchor =
        element.querySelector('a.image-anchor') ??
        (img.parent?.localName == 'a' ? img.parent : null);
    return NewsImage(
      src,
      full: resolve(anchor?.attributes['href']),
      caption:
          element.querySelector('figcaption')?.text.trim() ??
          img.attributes['alt'] ??
          '',
    );
  }

  void walk(dom.Node node) {
    if (node is dom.Text) {
      if (node.text.trim().isNotEmpty) {
        blocks.add(NewsBlock(NewsBlockKind.text, runs: inline(node)));
      }
      return;
    }
    if (node is! dom.Element) return;
    final tag = node.localName;
    if (['script', 'style', 'noscript'].contains(tag) ||
        node.attributes.containsKey('hidden')) {
      return;
    }
    if (node.classes.contains('image-block')) {
      final figures = node.querySelectorAll('figure');
      final images = [
        for (final el
            in figures.isEmpty ? node.querySelectorAll('img') : figures)
          if (picture(el) case final image?) image,
      ];
      if (images.isNotEmpty) {
        blocks.add(
          NewsBlock(
            images.length > 1 ? NewsBlockKind.gallery : NewsBlockKind.image,
            images: List.unmodifiable(images),
          ),
        );
      }
      return;
    }
    if (tag == 'figure' || tag == 'img') {
      final image = picture(node);
      if (image != null) {
        blocks.add(NewsBlock(NewsBlockKind.image, images: [image]));
      }
      return;
    }
    if (tag == 'iframe' ||
        tag == 'video' ||
        tag == 'object' ||
        tag == 'embed') {
      final src = resolve(
        node.attributes['src'] ??
            node.attributes['data'] ??
            node.querySelector('source')?.attributes['src'],
      );
      blocks.add(
        NewsBlock(
          NewsBlockKind.media,
          url: src,
          label: node.attributes['title'] ?? '',
          directVideo: tag == 'video',
        ),
      );
      return;
    }
    if (tag == 'table') {
      blocks.add(
        NewsBlock(
          NewsBlockKind.table,
          rows: [
            for (final row in node.querySelectorAll('tr'))
              [
                for (final cell in row.querySelectorAll('th,td'))
                  cell.text.trim(),
              ],
          ],
        ),
      );
      return;
    }
    if (tag != null && RegExp(r'^h[1-6]$').hasMatch(tag)) {
      blocks.add(
        NewsBlock(
          NewsBlockKind.heading,
          runs: inline(node),
          level: int.parse(tag.substring(1)),
        ),
      );
      return;
    }
    if (['p', 'li', 'blockquote'].contains(tag) &&
        node.querySelector('img, iframe, video, table') == null) {
      final runs = inline(node);
      if (runs.any((r) => r.text.trim().isNotEmpty)) {
        blocks.add(
          NewsBlock(
            tag == 'blockquote' ? NewsBlockKind.quote : NewsBlockKind.text,
            runs: [if (tag == 'li') const NewsRun('• '), ...runs],
          ),
        );
      }
      return;
    }
    if (tag == 'a' && node.querySelector('img') == null) {
      final href = resolve(node.attributes['href']);
      if (href != null) {
        blocks.add(
          NewsBlock(NewsBlockKind.link, url: href, label: node.text.trim()),
        );
      }
      return;
    }
    for (final child in node.nodes) {
      walk(child);
    }
  }

  final heroMedia = doc.querySelector(
    '.hero-visual iframe, .hero-visual video',
  );
  if (heroMedia != null) walk(heroMedia);
  for (final node in body.nodes) {
    walk(node);
  }
  final related = doc.querySelector('.related-pages, .related-articles');
  if (related != null)
    for (final a in related.querySelectorAll('a[href]')) {
      final href = resolve(a.attributes['href']);
      if (href != null) {
        blocks.add(
          NewsBlock(NewsBlockKind.link, url: href, label: a.text.trim()),
        );
      }
    }
  if (blocks.isEmpty) throw const FormatException('Empty news article');
  return GtNewsArticle(
    url: url,
    title: title,
    category: doc.querySelector('.news-title .category')?.text.trim() ?? '',
    date: doc.querySelector('.publish-date')?.text.trim() ?? '',
    hero: resolve(doc.querySelector('.hero-visual img')?.attributes['src']),
    blocks: List.unmodifiable(blocks),
  );
}
