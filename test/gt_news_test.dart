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
