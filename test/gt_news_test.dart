import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:gt7_companion/widgets/home/news_section.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/models/gt_news.dart';
import 'package:gt7_companion/repositories/gt_news_repository.dart';
import 'package:gt7_companion/services/app_settings_service.dart';
import 'package:gt7_companion/services/gt_news_service.dart';

Map<String, dynamic> row(int id, {String language = 'en'}) => {
  'href': '/${language == 'ru' ? 'ru' : 'us'}/news/00_$id.html',
  'title': '$language News $id',
  'publishedDate':
      '2026-12-0$id'
      'T10:00:00Z',
  'categoryName': 'GT7',
  'mainImageThumbnailSrc': '/images/c/photo$id.jpg',
};
String listing(String language) => jsonEncode([
  row(1, language: language),
  row(2, language: language),
  row(3, language: language),
]);
Future<void> settle(GtNewsRepository repo) async {
  await repo.refresh();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Archive pages are full-sized, deduplicated and retry the failed page',
    () async {
      SharedPreferences.setMockInitialValues({});
      final settings = AppSettingsService();
      await settings.load();
      await settings.setLanguage(AppLanguage.english);
      var fail = true;
      final pages = <String>[];
      final source = GtNewsService(
        client: MockClient((request) async {
          final page = request.url.queryParameters['p'];
          if (page == null) return http.Response(listing('en'), 200);
          pages.add(page);
          if (page == '1' && fail) return http.Response('offline', 503);
          if (page == '2') return http.Response('[]', 200);
          final start = page == '0' ? 1 : 19;
          return http.Response(
            jsonEncode([
              for (var i = start; i < start + 20; i++)
                {
                  ...row(1),
                  'href': '/us/news/item_$i.html',
                  'title': 'News $i',
                  'publishedDate': DateTime.utc(
                    2026,
                    12,
                    10,
                  ).subtract(Duration(days: i)).toIso8601String(),
                },
            ]),
            200,
          );
        }),
      );
      final repo = GtNewsRepository(source, settings);
      addTearDown(() {
        repo.dispose();
        source.dispose();
        settings.dispose();
      });
      await repo.refresh();
      await Future.wait([repo.loadArchive(), repo.loadArchive()]);
      expect(repo.archiveItems.length, 20);
      expect(repo.snapshot!.items.length, 3);
      expect(pages, ['0']);
      await repo.loadArchive(more: true);
      expect(repo.archiveError, isNotNull);
      expect(repo.archiveItems.length, 20);
      fail = false;
      await repo.loadArchive(more: true);
      expect(repo.archiveItems.length, 38);
      expect(repo.archiveError, isNull);
      await repo.loadArchive(more: true);
      expect(repo.archiveHasMore, isFalse);
      expect(pages, ['0', '1', '1', '2']);
      await repo.loadArchive(more: true);
      expect(pages.length, 4);
    },
  );
  test('Archive ignores late pages after a language change', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettingsService();
    await settings.load();
    await settings.setLanguage(AppLanguage.russian);
    final late = Completer<http.Response>();
    final source = GtNewsService(
      client: MockClient((request) async {
        if (request.url.queryParameters['p'] != null &&
            request.url.path.startsWith('/ru/'))
          return late.future;
        return http.Response(
          listing(request.url.path.startsWith('/ru/') ? 'ru' : 'en'),
          200,
        );
      }),
    );
    final repo = GtNewsRepository(source, settings);
    addTearDown(() {
      repo.dispose();
      source.dispose();
      settings.dispose();
    });
    await repo.refresh();
    final first = repo.loadArchive();
    await settings.setLanguage(AppLanguage.english);
    await repo.loadArchive();
    late.complete(http.Response(listing('ru'), 200));
    await first;
    expect(repo.archiveLanguage, 'en');
    expect(
      repo.archiveItems.every((item) => item.title.startsWith('en')),
      isTrue,
    );
    expect(repo.isArchiveLoading, isFalse);
  });
  test('Official default image types survive the saved news cache', () {
    for (final entry in {
      'info': '01_information',
      'sport': '02_sportmode',
      'maintenance': '03_maintenance',
      'update': '04_update',
      'unknown': '01_information',
    }.entries) {
      final item = GtNewsItem.fromJson({
        ...row(1),
        'mainImageThumbnailSrc': null,
        'defaultImageType': entry.key,
      });
      expect(item.image, isNull);
      expect(item.placeholderAsset, 'assets/images/news_${entry.value}.jpg');
      final restored = GtNewsItem.fromJson(item.toJson());
      expect(restored.placeholderAsset, item.placeholderAsset);
      expect(restored.defaultImageType, entry.key);
    }
    expect(GtNewsItem.fromJson(row(1)).image?.path, '/images/c/photo1.jpg');
    expect(
      GtNewsItem.fromJson(row(1)).placeholderAsset,
      'assets/images/news_01_information.jpg',
    );
  });
  for (final width in [320.0, 1280.0]) {
    testWidgets('Cached news remains readable at $width and text scale 1.5', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        AppSettingsService.languageKey: 'russian',
      });
      final fixture = await tester.runAsync(() async {
        final settings = AppSettingsService();
        await settings.load();
        final source = GtNewsService(
          client: MockClient((_) async => http.Response('offline', 503)),
        );
        final repo = GtNewsRepository(source, settings);
        await repo.refresh();
        repo.snapshot = GtNewsSnapshot(
          items: [
            for (var i = 1; i <= 3; i++)
              GtNewsItem.fromJson({
                ...row(i, language: 'ru'),
                'title': i == 1
                    ? 'Короткая новость'
                    : 'Длинный заголовок новости об обновлении Gran Turismo 7 и новых автомобилях',
                'mainImageThumbnailSrc': null,
                'defaultImageType': ['update', 'maintenance', 'sport'][i - 1],
              }),
          ],
          language: 'ru',
          fetchedAt: DateTime.now(),
        );
        return (settings, source, repo);
      });
      final (settings, source, repo) = fixture!;
      addTearDown(() {
        repo.dispose();
        source.dispose();
        settings.dispose();
      });
      await tester.pumpWidget(
        ChangeNotifierProvider<GtNewsRepository>.value(
          value: repo,
          child: MaterialApp(
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.5)),
              child: child!,
            ),
            home: const Scaffold(
              body: SingleChildScrollView(child: NewsSection()),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('home-news')), findsOneWidget);
      expect(
        find.text('Сохранённые новости · Ошибка обновления'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      for (final asset in ['04_update', '03_maintenance', '02_sportmode']) {
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName ==
                    'assets/images/news_$asset.jpg',
          ),
          findsOneWidget,
        );
      }
      if (width >= 760) {
        final cards = find.descendant(
          of: find.byType(IntrinsicHeight),
          matching: find.byType(InkWell),
        );
        expect(cards, findsNWidgets(3));
        final firstHeight = tester.getSize(cards.first).height;
        for (var i = 1; i < 3; i++) {
          expect(tester.getSize(cards.at(i)).height, closeTo(firstHeight, .01));
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
  test(
    'Official JSON sorts, deduplicates and discards malformed/off-site rows',
    () {
      final items = GtNewsService.parse(
        jsonEncode([
          row(1),
          row(3),
          row(2),
          row(3),
          {...row(4), 'href': 'https://other.example/news/article'},
          {'title': 'missing url'},
        ]),
      );
      expect(items.map((item) => item.title), [
        'en News 3',
        'en News 2',
        'en News 1',
      ]);
      expect(items.first.image?.host, 'www.gran-turismo.com');
      expect(() => GtNewsService.parse('[]'), throwsFormatException);
    },
  );

  test('Russian source falls back explicitly to English', () async {
    final paths = <String>[];
    final source = GtNewsService(
      client: MockClient((request) async {
        paths.add(request.url.path);
        return request.url.path.startsWith('/ru/')
            ? http.Response('offline', 503)
            : http.Response(listing('en'), 200);
      }),
    );
    addTearDown(source.dispose);
    final snapshot = await source.fetch('ru');
    expect(snapshot.language, 'en');
    expect(paths, ['/ru/news/api/list/', '/us/news/api/list/']);
  });

  test(
    'Fresh cache avoids requests and failed refresh retains saved news',
    () async {
      final saved = GtNewsSnapshot(
        items: [GtNewsItem.fromJson(row(1))],
        language: 'en',
        fetchedAt: DateTime.now(),
      );
      SharedPreferences.setMockInitialValues({
        'gt_news_v1_en': jsonEncode(saved.toJson()),
        AppSettingsService.languageKey: 'english',
      });
      final settings = AppSettingsService();
      await settings.load();
      var requests = 0;
      final source = GtNewsService(
        client: MockClient((_) async {
          requests++;
          return http.Response('failed', 503);
        }),
      );
      final repo = GtNewsRepository(source, settings);
      addTearDown(() {
        repo.dispose();
        settings.dispose();
        source.dispose();
      });
      await settle(repo);
      expect(requests, 0);
      expect(repo.snapshot?.items.single.title, 'en News 1');
      await repo.refresh(force: true);
      expect(requests, 1);
      expect(repo.error, isNotNull);
      expect(repo.snapshot?.items.single.title, 'en News 1');
    },
  );

  test(
    'Concurrent refreshes coalesce and old-language response stays isolated',
    () async {
      SharedPreferences.setMockInitialValues({
        AppSettingsService.languageKey: 'english',
      });
      final settings = AppSettingsService();
      await settings.load();
      final english = Completer<http.Response>();
      var requests = 0;
      final source = GtNewsService(
        client: MockClient((request) async {
          requests++;
          if (request.url.path.startsWith('/us/')) return english.future;
          return http.Response(
            listing('ru'),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final repo = GtNewsRepository(source, settings);
      addTearDown(() {
        repo.dispose();
        settings.dispose();
        source.dispose();
      });
      final first = repo.refresh();
      final second = repo.refresh();
      await Future<void>.delayed(Duration.zero);
      await settings.setLanguage(AppLanguage.russian);
      await repo.refresh();
      expect(repo.snapshot?.language, 'ru');
      english.complete(http.Response(listing('en'), 200));
      await Future.wait([first, second]);
      expect(repo.snapshot?.language, 'ru');
      expect(requests, 2);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('gt_news_v1_en'), isTrue);
      expect(prefs.containsKey('gt_news_v1_ru'), isTrue);
    },
  );

  test('First offline launch finishes with retryable error', () async {
    SharedPreferences.setMockInitialValues({
      AppSettingsService.languageKey: 'english',
    });
    final settings = AppSettingsService();
    await settings.load();
    final source = GtNewsService(
      client: MockClient((_) async => http.Response('failed', 503)),
    );
    final repo = GtNewsRepository(source, settings);
    await settle(repo);
    expect(repo.snapshot, isNull);
    expect(repo.error, isNotNull);
    expect(repo.isLoading, isFalse);
    repo.dispose();
    settings.dispose();
    source.dispose();
  });
}
