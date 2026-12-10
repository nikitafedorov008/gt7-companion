// START_MODULE_CONTRACT
// PURPOSE: Native official news content, loading and reading within the app shell.
// SCOPE: Official news reader and media only.
// DEPENDS: M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// NewsMedia - Explicit media playback and source fallback.
// END_MODULE_MAP

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../l10n/ui_messages.dart';
import '../../models/gt_news_article.dart';

/// Media starts only after a tap; disposing the article disposes its web view.
class NewsMedia extends StatefulWidget {
  const NewsMedia({
    super.key,
    required this.block,
    required this.articleUrl,
    required this.openLink,
  });
  final NewsBlock block;
  final Uri articleUrl;
  final ValueChanged<Uri> openLink;
  @override
  State<NewsMedia> createState() => _NewsMediaState();
}

class _NewsMediaState extends State<NewsMedia> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && mounted && playing) {
      setState(() => playing = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.of(context)) playing = false;
  }

  bool playing = false, failed = false;
  @override
  Widget build(BuildContext context) {
    final block = widget.block, l = context.l10n, theme = Theme.of(context);
    final supported =
        !kIsWeb &&
        [
          TargetPlatform.macOS,
          TargetPlatform.iOS,
          TargetPlatform.android,
          TargetPlatform.windows,
        ].contains(defaultTargetPlatform);
    final canPlay =
        supported &&
        block.url != null &&
        GtNewsArticle.canEmbed(block.url!, directVideo: block.directVideo);
    if (!playing || !canPlay || failed) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              block.label.isEmpty ? l.newsMediaTitle : block.label,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text(
              failed
                  ? l.newsMediaError
                  : canPlay
                  ? l.newsMediaHint
                  : l.newsMediaUnsupported,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (canPlay)
                  FilledButton.icon(
                    key: const ValueKey('news-play-media'),
                    onPressed: () => setState(() {
                      playing = true;
                      failed = false;
                    }),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l.newsPlayMedia),
                  ),
                TextButton(
                  onPressed: () =>
                      widget.openLink(block.url ?? widget.articleUrl),
                  child: Text(l.newsOpenSource),
                ),
              ],
            ),
          ],
        ),
      );
    }
    final url = block.url!;
    final escaped = const HtmlEscape(
      HtmlEscapeMode.attribute,
    ).convert(url.toString());
    final content = block.directVideo
        ? '<video controls playsinline webkit-playsinline style="width:100%;height:100%" src="$escaped"></video>'
        : '<iframe src="$escaped" allow="encrypted-media; picture-in-picture; fullscreen" allowfullscreen referrerpolicy="strict-origin-when-cross-origin" style="border:0;width:100%;height:100%"></iframe>';
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => setState(() => playing = false),
              icon: const Icon(Icons.close),
            ),
            TextButton(
              onPressed: () => widget.openLink(url),
              child: Text(l.newsOpenSource),
            ),
          ],
        ),
        AspectRatio(
          aspectRatio: 16 / 9,
          child: InAppWebView(
            key: ValueKey('news-inline-media-$url'),
            initialData: InAppWebViewInitialData(
              data:
                  '<!doctype html><html><meta name="viewport" content="width=device-width,initial-scale=1"><body style="margin:0;background:#000;height:100vh">$content</body></html>',
              baseUrl: WebUri(widget.articleUrl.toString()),
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              mediaPlaybackRequiresUserGesture: true,
              allowsInlineMediaPlayback: true,
              javaScriptCanOpenWindowsAutomatically: false,
              supportMultipleWindows: false,
            ),
            onReceivedError: (_, request, error) {
              if (mounted && request.isForMainFrame == true) {
                setState(() => failed = true);
              }
            },
            onCreateWindow: (_, _) async => false,
          ),
        ),
      ],
    );
  }
}
