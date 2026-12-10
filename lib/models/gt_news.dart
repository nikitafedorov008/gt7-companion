import 'package:flutter/foundation.dart';

@immutable
class GtNewsItem {
  const GtNewsItem({
    required this.title,
    required this.url,
    required this.published,
    required this.category,
    this.image,
    this.defaultImageType = 'info',
  });
  final String title, category;
  final Uri url;
  final DateTime published;
  final Uri? image;
  final String defaultImageType;

  /// Same defaultImageType mapping as the official news listing.
  String get placeholderAsset => switch (defaultImageType) {
    'update' => 'assets/images/news_04_update.jpg',
    'maintenance' => 'assets/images/news_03_maintenance.jpg',
    'sport' => 'assets/images/news_02_sportmode.jpg',
    _ => 'assets/images/news_01_information.jpg',
  };

  static Uri? officialUrl(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    final uri = Uri.parse('https://www.gran-turismo.com').resolve(raw);
    return uri.scheme == 'https' &&
            uri.host == 'www.gran-turismo.com' &&
            !uri.hasPort
        ? uri
        : null;
  }

  factory GtNewsItem.fromJson(Map<String, dynamic> row) {
    final url = officialUrl(row['href']);
    final title = row['title'] as String? ?? '';
    final published = DateTime.tryParse(row['publishedDate'] as String? ?? '');
    if (url == null ||
        !url.path.contains('/news/') ||
        title.trim().isEmpty ||
        published == null) {
      throw const FormatException('Invalid official news item');
    }
    return GtNewsItem(
      title: title,
      url: url,
      published: published,
      category: row['categoryName'] as String? ?? '',
      image: officialUrl(row['mainImageThumbnailSrc']),
      defaultImageType: row['defaultImageType'] is String
          ? row['defaultImageType'] as String
          : 'info',
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'href': url.toString(),
    'publishedDate': published.toIso8601String(),
    'categoryName': category,
    'mainImageThumbnailSrc': image?.toString(),
    'defaultImageType': defaultImageType,
  };
}

@immutable
class GtNewsSnapshot {
  GtNewsSnapshot({
    required List<GtNewsItem> items,
    required this.language,
    required this.fetchedAt,
  }) : items = List.unmodifiable(items);
  final List<GtNewsItem> items;
  final String language;
  final DateTime fetchedAt;
  factory GtNewsSnapshot.fromJson(Map<String, dynamic> row) => GtNewsSnapshot(
    items: (row['items'] as List)
        .map(
          (value) =>
              GtNewsItem.fromJson(Map<String, dynamic>.from(value as Map)),
        )
        .toList(),
    language: row['language'] as String,
    fetchedAt: DateTime.parse(row['fetchedAt'] as String),
  );
  Map<String, dynamic> toJson() => {
    'items': items.map((item) => item.toJson()).toList(),
    'language': language,
    'fetchedAt': fetchedAt.toIso8601String(),
  };
}
