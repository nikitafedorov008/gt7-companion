import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../news/news_card.dart';
import 'package:provider/provider.dart';
import 'package:auto_route/auto_route.dart';
import '../../router/app_router.dart';
import '../../l10n/ui_messages.dart';
import '../../models/gt_news.dart';
import '../../repositories/gt_news_repository.dart';
import '../gt_loading_indicator.dart';
import 'section_heading.dart';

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
          SectionHeading(
            key: const ValueKey('home-news-heading'),
            title: l10n.homeNewsTitle,
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, bounds) {
              final controls = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: const ValueKey('news-open-archive'),
                    onPressed: () =>
                        context.router.push(NewsArchiveDisplayRoute()),
                    child: Text(l10n.newsAll),
                  ),
                  if (repo.isLoading)
                    const SizedBox.square(
                      dimension: 40,
                      child: Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: GtLoadingIndicator(),
                        ),
                      ),
                    )
                  else
                    IconButton(
                      key: const ValueKey('news-refresh'),
                      tooltip: l10n.newsRetry,
                      onPressed: () => repo.refresh(force: true),
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                ],
              );
              final status = snapshot == null
                  ? const SizedBox.shrink()
                  : Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          '${l10n.newsUpdated} ${DateFormat.yMd(Localizations.localeOf(context).toString()).add_Hm().format(snapshot.fetchedAt.toLocal())}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: .5,
                            ),
                          ),
                        ),
                        if (snapshot.language != repo.language)
                          Text(
                            l10n.newsEnglish,
                            style: theme.textTheme.labelSmall,
                          ),
                        if (repo.error != null)
                          Text(
                            l10n.newsCached,
                            style: theme.textTheme.labelSmall,
                          ),
                      ],
                    );
              if (bounds.maxWidth >= 600) {
                return Row(
                  children: [
                    Expanded(child: status),
                    controls,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: Alignment.centerRight, child: controls),
                  if (snapshot != null) status,
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          if (snapshot != null) ...[
            LayoutBuilder(
              builder: (context, bounds) {
                final wide = bounds.maxWidth >= 760;
                final cards = [
                  for (final item in snapshot.items)
                    NewsCard(item: item, compact: !wide),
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
