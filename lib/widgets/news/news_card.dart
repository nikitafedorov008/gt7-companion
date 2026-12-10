// START_MODULE_CONTRACT
// PURPOSE: Shared official news card with local default artwork.
// SCOPE: Home and archive card layout and article navigation.
// DEPENDS: M-NEWS-READER, M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// NewsCard - Responsive news preview opening the native reader.
// END_MODULE_MAP

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/gt_news.dart';
import '../../router/app_router.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({required this.item, required this.compact});
  final GtNewsItem item;
  final bool compact;
  void _open(BuildContext context) {
    context.router.push(
      NewsArticleDisplayRoute(url: item.url, initialTitle: item.title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Image.asset(
      item.placeholderAsset,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    final picture = item.image == null
        ? placeholder
        : CachedNetworkImage(
            imageUrl: item.image.toString(),
            fit: BoxFit.cover,
            memCacheWidth: 720,
            placeholder: (_, _) => placeholder,
            errorWidget: (_, _, _) => placeholder,
          );
    final text = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.yMMMd(
              Localizations.localeOf(context).toString(),
            ).format(item.published.toLocal()),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: .5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            maxLines: compact ? 4 : 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
    return Material(
      color: theme.colorScheme.surface.withValues(alpha: .85),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('news-card-${item.url.path}'),
        onTap: () => _open(context),
        child: compact
            ? Row(
                children: [
                  SizedBox(width: 100, height: 100, child: picture),
                  Expanded(child: text),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(aspectRatio: 16 / 9, child: picture),
                  text,
                ],
              ),
      ),
    );
  }
}
