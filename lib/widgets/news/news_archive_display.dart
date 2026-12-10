// START_MODULE_CONTRACT
// PURPOSE: Browse older official news within the shared application shell.
// SCOPE: Paginated news list and navigation to the native article reader.
// DEPENDS: M-NEWS-READER, M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// NewsArchiveDisplay - Older news with pagination, refresh and return navigation.
// END_MODULE_MAP

import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/ui_messages.dart';
import '../../repositories/gt_news_repository.dart';
import '../gt_loading_indicator.dart';
import '../window_navigation_safe_area.dart';
import 'news_card.dart';

@RoutePage()
class NewsArchiveDisplay extends StatefulWidget {
  const NewsArchiveDisplay({super.key, this.onClose});
  final VoidCallback? onClose;
  @override
  State<NewsArchiveDisplay> createState() => _NewsArchiveDisplayState();
}

class _NewsArchiveDisplayState extends State<NewsArchiveDisplay> {
  @override
  void initState() {
    super.initState();
    final repo = context.read<GtNewsRepository>();
    unawaited(Future.microtask(repo.loadArchive));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: WindowNavigationSafeArea(
      child: SafeArea(
        child: Consumer<GtNewsRepository>(
          builder: (context, repo, _) {
            final l = context.l10n;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.newsAll,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('news-archive-refresh'),
                        tooltip: l.newsRetry,
                        onPressed: repo.isArchiveLoading
                            ? null
                            : () => repo.loadArchive(force: true),
                        icon: const Icon(Icons.refresh),
                      ),
                      IconButton(
                        key: const ValueKey('news-archive-close'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed:
                            widget.onClose ??
                            () {
                              context.router.maybePop();
                            },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: RefreshIndicator(
                        onRefresh: () => repo.loadArchive(force: true),
                        child: ListView.separated(
                          key: const PageStorageKey('news-archive-list'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                          itemCount: repo.archiveItems.length + 1,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index < repo.archiveItems.length) {
                              return NewsCard(
                                item: repo.archiveItems[index],
                                compact: true,
                              );
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Column(
                                children: [
                                  if (repo.archiveLanguage != null &&
                                      repo.archiveLanguage != repo.language)
                                    Text(l.newsEnglish),
                                  if (repo.archiveError != null) ...[
                                    Text(
                                      l.newsEmpty,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  if (repo.isArchiveLoading)
                                    const Center(child: GtLoadingIndicator())
                                  else if (repo.archiveHasMore)
                                    TextButton.icon(
                                      key: const ValueKey('news-load-more'),
                                      onPressed: () =>
                                          repo.loadArchive(more: true),
                                      icon: Icon(
                                        repo.archiveError != null
                                            ? Icons.refresh
                                            : Icons.expand_more,
                                      ),
                                      label: Text(
                                        repo.archiveError != null
                                            ? l.newsRetry
                                            : l.newsLoadMore,
                                      ),
                                    )
                                  else
                                    Text(l.newsArchiveEnd),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
