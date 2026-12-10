import 'dart:convert';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:gt7_companion/models/gt_news.dart';
import 'package:gt7_companion/repositories/gt_news_repository.dart';
import 'package:gt7_companion/services/gt_news_service.dart';
import 'package:gt7_companion/services/app_settings_service.dart';
import 'package:gt7_companion/router/app_router.dart';
import 'package:gt7_companion/widgets/home/news_section.dart';
import 'package:gt7_companion/widgets/news/news_article_display.dart';
import 'package:gt7_companion/widgets/news/news_media.dart';
import 'package:gt7_companion/widgets/news/news_archive_display.dart';
import 'package:gt7_companion/widgets/news/news_card.dart';
import 'package:gt7_companion/widgets/window_navigation_safe_area.dart';
import 'gt_news_article_test.dart' show sample, url;

Future<GtNewsRepository> repository(
  WidgetTester tester,
  http.Client client,
) async {
  SharedPreferences.setMockInitialValues({});
  final settings = AppSettingsService();
  await settings.load();
  final source = GtNewsService(client: client);
  final repo = GtNewsRepository(source, settings);
  await repo.refresh();
  addTearDown(() {
    repo.dispose();
    source.dispose();
    settings.dispose();
  });
  return repo;
}

void main() {
  for (final width in [320.0, 1280.0]) {
    for (final language in ['ru', 'en']) {
      testWidgets(
        'Archive fits $width in $language with enlarged text and local images',
        (tester) async {
          tester.view.physicalSize = Size(width, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final repo = await repository(
            tester,
            MockClient(
              (request) async => http.Response(
                jsonEncode([
                  for (var i = 1; i <= 3; i++)
                    {
                      'href': '/us/news/old_$i.html',
                      'title': 'Older news with a long title $i',
                      'publishedDate': '2026-10-01T10:00:00Z',
                      'categoryName': 'GT7',
                      'defaultImageType': 'update',
                    },
                ]),
                200,
              ),
            ),
          );
          await repo.loadArchive();
          var closed = false;
          await tester.pumpWidget(
            ChangeNotifierProvider.value(
              value: repo,
              child: MaterialApp(
                locale: Locale(language),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(1.5),
                    disableAnimations: true,
                  ),
                  child: child!,
                ),
                home: NewsArchiveDisplay(onClose: () => closed = true),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(NewsCard), findsNWidgets(3));
          expect(find.byKey(const ValueKey('news-load-more')), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('news-archive-close')));
          expect(closed, isTrue);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  for (final width in [320.0, 390.0, 844.0, 1280.0, 1920.0])
    for (final scale in [1.0, 1.5]) {
      for (final language in ['ru', 'en']) {
        testWidgets(
          'Reader fits $width at $scale in $language with gallery table and media',
          (tester) async {
            tester.view.physicalSize = Size(width, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final repo = await repository(
              tester,
              MockClient(
                (request) async => http.Response(
                  request.url.path.endsWith('/api/list/') ? '[]' : sample,
                  200,
                ),
              ),
            );
            await repo.article(url);
            var closed = false, externals = 0;
            await tester.pumpWidget(
              ChangeNotifierProvider.value(
                value: repo,
                child: MaterialApp(
                  theme: ThemeData.dark(),
                  locale: Locale(language),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      disableAnimations: true,
                    ),
                    child: child!,
                  ),
                  home: NewsArticleDisplay(
                    url: url,
                    onClose: () => closed = true,
                    openExternal: (_) async {
                      externals++;
                      return true;
                    },
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('GT7 update'), findsOneWidget);
            expect(externals, 0);
            expect(tester.takeException(), isNull);
            if (width == 390 && scale == 1 && language == 'ru') {
              await tester.tap(
                find.byKey(
                  const ValueKey(
                    'news-image-https://www.gran-turismo.com/images/hero.jpg',
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(find.byType(InteractiveViewer), findsOneWidget);
              await tester.tap(find.byKey(const ValueKey('news-image-close')));
              await tester.pumpAndSettle();
              expect(find.text('GT7 update'), findsOneWidget);
            }
            final scroll = find
                .descendant(
                  of: find.byKey(const ValueKey('news-article-scroll')),
                  matching: find.byType(Scrollable),
                )
                .first;
            await tester.scrollUntilVisible(
              find.text('Other interactive content'),
              400,
              scrollable: scroll,
            );
            expect(find.text('Caption one'), findsOneWidget);
            expect(find.text('GT-R'), findsOneWidget);
            expect(find.byType(NewsMedia), findsNWidgets(3));
            expect(tester.takeException(), isNull);
            expect(externals, 0);
            await tester.tap(find.byKey(const ValueKey('news-reader-close')));
            expect(closed, true);
            await tester.pumpWidget(const SizedBox());
          },
        );
      }
    }
  testWidgets(
    'Retry loads failed article; external source is an explicit action',
    (tester) async {
      var failed = true, opened = false;
      final repo = await repository(
        tester,
        MockClient(
          (request) async => http.Response(
            request.url.path.endsWith('/api/list/') ? '[]' : sample,
            failed ? 503 : 200,
          ),
        ),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: repo,
          child: MaterialApp(
            home: NewsArticleDisplay(
              url: url,
              onClose: () {},
              openExternal: (_) async {
                opened = true;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('news-article-retry')), findsOneWidget);
      expect(opened, false);
      failed = false;
      await tester.tap(find.byKey(const ValueKey('news-article-retry')));
      await tester.pump();
      await tester.pump();
      expect(find.text('GT7 update'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('news-open-source')));
      await tester.pump();
      expect(opened, true);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'News card stays in the shell, returns home and reuses article cache',
    (tester) async {
      var articleRequests = 0;
      final repo = await repository(
        tester,
        MockClient((request) async {
          if (request.url.path.endsWith('/api/list/')) {
            return http.Response(
              request.url.queryParameters.containsKey('p')
                  ? jsonEncode([
                      {
                        'href': url.toString(),
                        'title': 'Older news',
                        'publishedDate': '2026-10-01T10:00:00Z',
                        'categoryName': 'GT7',
                      },
                    ])
                  : '[]',
              200,
            );
          }
          articleRequests++;
          return http.Response(sample, 200);
        }),
      );
      repo.snapshot = GtNewsSnapshot(
        items: [
          GtNewsItem(
            title: 'Open this news',
            url: url,
            published: DateTime(2026, 12, 10),
            category: 'GT7',
          ),
        ],
        language: 'en',
        fetchedAt: DateTime.now(),
      );
      final router = RootStackRouter.build(
        routes: [
          AutoRoute(
            initial: true,
            page: PageInfo.builder(
              'Shell',
              builder: (context, _) => Scaffold(
                appBar: AppBar(title: const Text('Shared toolbar')),
                body: const WindowNavigationScope(
                  hasTopNavigation: true,
                  child: AutoRouter(),
                ),
              ),
            ),
            children: [
              AutoRoute(
                initial: true,
                page: PageInfo.builder(
                  'Home',
                  builder: (context, _) =>
                      const SingleChildScrollView(child: NewsSection()),
                ),
              ),
              AutoRoute(page: NewsArticleDisplayRoute.page, path: 'news'),
              AutoRoute(page: NewsArchiveDisplayRoute.page, path: 'all-news'),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: repo,
          child: MaterialApp.router(
            routerConfig: router.config(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('news-card-${url.path}')));
      await tester.pumpAndSettle();
      expect(find.text('GT7 update'), findsOneWidget);
      expect(find.text('Shared toolbar'), findsOneWidget);
      expect(articleRequests, 1);
      await tester.tap(find.byKey(const ValueKey('news-reader-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-news')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('news-card-${url.path}')));
      await tester.pumpAndSettle();
      expect(articleRequests, 1);
      await tester.tap(find.byKey(const ValueKey('news-reader-close')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('news-open-archive')));
      await tester.pumpAndSettle();
      expect(find.byType(NewsArchiveDisplay), findsOneWidget);
      expect(find.text('Shared toolbar'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('news-card-${url.path}')));
      await tester.pumpAndSettle();
      expect(find.text('GT7 update'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('news-reader-close')));
      await tester.pumpAndSettle();
      expect(find.byType(NewsArchiveDisplay), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('news-archive-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-news')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
