// START_MODULE_CONTRACT
// PURPOSE: Native official news content, loading and reading within the app shell.
// SCOPE: Official news reader and media only.
// DEPENDS: M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// NewsArticleDisplay - Native reader and image zoom.
// END_MODULE_MAP

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/ui_messages.dart';
import '../../models/gt_news_article.dart';
import '../../repositories/gt_news_repository.dart';
import '../../router/app_router.dart';
import '../gt_loading_indicator.dart';
import '../window_navigation_safe_area.dart';
import 'news_media.dart';

@RoutePage()
class NewsArticleDisplay extends StatefulWidget {
  const NewsArticleDisplay({
    super.key,
    required this.url,
    this.initialTitle,
    this.onClose,
    this.openExternal,
  });
  final Uri url;
  final String? initialTitle;
  final VoidCallback? onClose;
  final Future<bool> Function(Uri)? openExternal;
  @override
  State<NewsArticleDisplay> createState() => _NewsArticleDisplayState();
}

class _NewsArticleDisplayState extends State<NewsArticleDisplay> {
  late Future<GtNewsArticle> _article;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant NewsArticleDisplay old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _load();
  }

  void _load({bool force = false}) {
    _article = context.read<GtNewsRepository>().article(
      widget.url,
      force: force,
    );
  }

  Future<void> _external(Uri url) async {
    var opened = false;
    try {
      opened =
          await (widget.openExternal?.call(url) ??
              launchUrl(url, mode: LaunchMode.externalApplication));
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.uiCouldNotOpenTheWebsitePleaseRetry),
        ),
      );
    }
  }

  void _link(Uri url) {
    if (GtNewsArticle.isArticle(url)) {
      context.router.push(NewsArticleDisplayRoute(url: url));
    } else {
      _external(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    return Scaffold(
      body: WindowNavigationSafeArea(
        child: SafeArea(
          child: Column(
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
                        l.newsTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('news-open-source'),
                      tooltip: l.newsOpenSource,
                      onPressed: () => _external(widget.url),
                      icon: const Icon(Icons.open_in_new),
                    ),
                    IconButton(
                      key: const ValueKey('news-reader-close'),
                      tooltip: l.close,
                      onPressed:
                          widget.onClose ?? () => context.router.maybePop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<GtNewsArticle>(
                  future: _article,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: GtLoadingIndicator());
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l.newsArticleError,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                key: const ValueKey('news-article-retry'),
                                onPressed: () =>
                                    setState(() => _load(force: true)),
                                child: Text(l.newsRetry),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final a = snapshot.data!;
                    return SingleChildScrollView(
                      key: const ValueKey('news-article-scroll'),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 960),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                            child: SelectionArea(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    [
                                      a.category,
                                      a.date,
                                    ].where((s) => s.isNotEmpty).join(' · '),
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    a.title,
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 24),
                                  if (a.hero != null) ...[
                                    _Picture(
                                      image: NewsImage(a.hero!),
                                      open: () =>
                                          _enlarge(context, NewsImage(a.hero!)),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                  for (var i = 0; i < a.blocks.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 20,
                                      ),
                                      child: _block(context, a.blocks[i], i),
                                    ),
                                  const Divider(),
                                  Text(
                                    l.newsSourceAttribution,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _block(BuildContext context, NewsBlock block, int index) {
    final theme = Theme.of(context);
    switch (block.kind) {
      case NewsBlockKind.text:
        return _ArticleText(
          runs: block.runs,
          onLink: _link,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
        );
      case NewsBlockKind.heading:
        return _ArticleText(
          runs: block.runs,
          onLink: _link,
          style: block.level <= 2
              ? theme.textTheme.headlineSmall
              : theme.textTheme.titleLarge,
        );
      case NewsBlockKind.quote:
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: theme.colorScheme.outline, width: 2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _ArticleText(
              runs: block.runs,
              onLink: _link,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        );
      case NewsBlockKind.image:
        return _Picture(
          image: block.images.first,
          open: () => _enlarge(context, block.images.first),
        );
      case NewsBlockKind.gallery:
        return LayoutBuilder(
          builder: (context, bounds) {
            final columns = bounds.maxWidth >= 680 ? 2 : 1,
                width = (bounds.maxWidth - 16 * (columns - 1)) / columns;
            return Wrap(
              spacing: 16,
              runSpacing: 20,
              children: [
                for (final image in block.images)
                  SizedBox(
                    width: width,
                    child: _Picture(
                      image: image,
                      open: () => _enlarge(context, image),
                    ),
                  ),
              ],
            );
          },
        );
      case NewsBlockKind.table:
        final columns = block.rows.fold<int>(
          0,
          (n, row) => row.length > n ? row.length : n,
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            border: TableBorder.all(color: theme.colorScheme.outlineVariant),
            children: [
              for (final row in block.rows)
                TableRow(
                  children: [
                    for (var i = 0; i < columns; i++)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          i < row.length ? row[i] : '',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      case NewsBlockKind.media:
        return NewsMedia(
          key: ValueKey('news-media-$index'),
          block: block,
          articleUrl: widget.url,
          openLink: _external,
        );
      case NewsBlockKind.link:
        return Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _link(block.url!),
            child: Text(
              block.label.isEmpty ? block.url.toString() : block.label,
            ),
          ),
        );
    }
  }

  void _enlarge(BuildContext context, NewsImage image) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: .5,
                  maxScale: 5,
                  child: CachedNetworkImage(
                    imageUrl: (image.full ?? image.url).toString(),
                    fit: BoxFit.contain,
                    placeholder: (_, _) =>
                        const Center(child: GtLoadingIndicator()),
                    errorWidget: (_, _, _) =>
                        Center(child: Text(context.l10n.newsImageError)),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: IconButton(
                  key: const ValueKey('news-image-close'),
                  tooltip: context.l10n.close,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture({required this.image, required this.open});
  final NewsImage image;
  final VoidCallback open;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        button: true,
        label: context.l10n.newsEnlargeImage,
        child: InkWell(
          key: ValueKey('news-image-${image.url}'),
          onTap: open,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: CachedNetworkImage(
              imageUrl: image.url.toString(),
              fit: BoxFit.contain,
              memCacheWidth: 1600,
              placeholder: (_, _) => const Center(child: GtLoadingIndicator()),
              errorWidget: (_, _, _) =>
                  Center(child: Text(context.l10n.newsImageError)),
            ),
          ),
        ),
      ),
      if (image.caption.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            image.caption,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
    ],
  );
}

class _ArticleText extends StatefulWidget {
  const _ArticleText({
    required this.runs,
    required this.onLink,
    required this.style,
  });
  final List<NewsRun> runs;
  final ValueChanged<Uri> onLink;
  final TextStyle? style;
  @override
  State<_ArticleText> createState() => _ArticleTextState();
}

class _ArticleTextState extends State<_ArticleText> {
  final _recognizers = <TapGestureRecognizer>[];
  void _clear() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    return Text.rich(
      TextSpan(
        children: [
          for (final run in widget.runs)
            TextSpan(
              text: run.text,
              style: TextStyle(
                fontWeight: run.bold ? FontWeight.w700 : null,
                fontStyle: run.italic ? FontStyle.italic : null,
                color: run.url != null
                    ? Theme.of(context).colorScheme.primary
                    : null,
                decoration: run.url != null ? TextDecoration.underline : null,
              ),
              recognizer: run.url == null
                  ? null
                  : (_recognizers..add(
                          TapGestureRecognizer()
                            ..onTap = () => widget.onLink(run.url!),
                        ))
                        .last,
            ),
        ],
      ),
      style: widget.style,
    );
  }
}
