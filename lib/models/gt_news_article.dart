// START_MODULE_CONTRACT
// PURPOSE: Native official news content, loading and reading within the app shell.
// SCOPE: Official news reader and media only.
// DEPENDS: M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// NewsBlockKind - Editorial content kinds.
// NewsRun - Inline styled text.
// NewsImage - Illustration and caption.
// NewsBlock - Ordered editorial block.
// GtNewsArticle - Parsed article and URL policy.
// END_MODULE_MAP

import 'package:flutter/foundation.dart';

/// Public article content, in source order. No executable site markup is kept.
enum NewsBlockKind { text, heading, quote, image, gallery, table, media, link }

@immutable
class NewsRun {
  const NewsRun(this.text, {this.url, this.bold = false, this.italic = false});
  final String text;
  final Uri? url;
  final bool bold, italic;
}

@immutable
class NewsImage {
  const NewsImage(this.url, {this.full, this.caption = ''});
  final Uri url;
  final Uri? full;
  final String caption;
}

@immutable
class NewsBlock {
  const NewsBlock(
    this.kind, {
    this.runs = const [],
    this.images = const [],
    this.rows = const [],
    this.url,
    this.level = 2,
    this.label = '',
    this.directVideo = false,
  });
  final NewsBlockKind kind;
  final List<NewsRun> runs;
  final List<NewsImage> images;
  final List<List<String>> rows;
  final Uri? url;
  final int level;
  final String label;
  final bool directVideo;
}

@immutable
class GtNewsArticle {
  const GtNewsArticle({
    required this.url,
    required this.title,
    required this.blocks,
    this.category = '',
    this.date = '',
    this.hero,
  });
  final Uri url;
  final String title, category, date;
  final Uri? hero;
  final List<NewsBlock> blocks;

  static bool isArticle(Uri url) =>
      url.scheme == 'https' &&
      url.host == 'www.gran-turismo.com' &&
      !url.hasPort &&
      url.userInfo.isEmpty &&
      RegExp(
        r'^/[a-z]{2}/(?:gt7/)?news/[A-Za-z0-9_-]+\.html$',
      ).hasMatch(url.path);

  static Uri? resolve(String? raw, Uri base) {
    if (raw == null || raw.trim().isEmpty) return null;
    final reference = Uri.tryParse(raw.trim());
    if (reference == null) return null;
    final url = base.resolveUri(reference);
    return url.scheme == 'https' &&
            url.host.isNotEmpty &&
            url.userInfo.isEmpty &&
            !url.hasPort
        ? url
        : null;
  }

  static bool canEmbed(Uri url, {bool directVideo = false}) {
    if (url.scheme != 'https' || url.hasPort || url.userInfo.isNotEmpty) {
      return false;
    }
    if (directVideo) {
      return url.host == 'www.gran-turismo.com' &&
          RegExp(r'\.(mp4|webm|m4v)$', caseSensitive: false).hasMatch(url.path);
    }
    return ([
              'www.youtube.com',
              'www.youtube-nocookie.com',
              'youtube.com',
              'youtube-nocookie.com',
            ].contains(url.host) &&
            RegExp(r'^/embed/[A-Za-z0-9_-]+$').hasMatch(url.path)) ||
        (url.host == 'player.vimeo.com' &&
            RegExp(r'^/video/\d+$').hasMatch(url.path));
  }
}
