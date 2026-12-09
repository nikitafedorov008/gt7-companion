import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/ui_messages.dart';
import '../../models/gt_news.dart';
import '../../repositories/gt_news_repository.dart';
import '../gt_loading_indicator.dart';

class NewsSection extends StatelessWidget {
  const NewsSection({super.key});
  @override
  Widget build(BuildContext context) => Consumer<GtNewsRepository>(
    builder: (context, repo, _) {
      final theme = Theme.of(context), l10n = context.l10n;
      final snapshot = repo.snapshot;
      return Column(
        key: const ValueKey('home-news'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.newsTitle, style: theme.textTheme.titleMedium),
              ),
              if (repo.isLoading)
                const SizedBox.square(
                  dimension: 20,
                  child: GtLoadingIndicator(),
                )
              else
                IconButton(
                  tooltip: l10n.newsRetry,
                  onPressed: () => repo.refresh(force: true),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
            ],
          ),
          if (snapshot != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    '${l10n.newsUpdated} ${DateFormat.yMd(Localizations.localeOf(context).toString()).add_Hm().format(snapshot.fetchedAt.toLocal())}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: .5),
                    ),
                  ),
                  if (snapshot.language != repo.language)
                    Text(l10n.newsEnglish, style: theme.textTheme.labelSmall),
                  if (repo.error != null)
                    Text(l10n.newsCached, style: theme.textTheme.labelSmall),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (context, bounds) {
                final wide = bounds.maxWidth >= 760;
                final cards = [
                  for (final item in snapshot.items)
                    _NewsCard(item: item, compact: !wide),
                ];
                if (!wide) return Column(spacing: 10, children: cards);
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [for (final card in cards) Expanded(child: card)],
                  ),
                );
              },
            ),
          ] else if (!repo.isLoading)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: .65),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.newsEmpty)),
                  TextButton(
                    onPressed: () => repo.refresh(force: true),
                    child: Text(l10n.newsRetry),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.item, required this.compact});
  final GtNewsItem item;
  final bool compact;
  Future<void> _open(BuildContext context) async {
    final message = context.l10n.uiCouldNotOpenTheWebsitePleaseRetry;
    try {
      if (await launchUrl(item.url, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      /* Keep the home page usable if the host browser is unavailable. */
    }
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.newspaper_outlined)),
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
