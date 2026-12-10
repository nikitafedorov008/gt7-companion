import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/models/gt_news_article.dart';
import 'package:gt7_companion/services/gt_news_service.dart';
import 'package:gt7_companion/repositories/gt_news_repository.dart';
import 'package:gt7_companion/services/app_settings_service.dart';

const sample = '''<html><nav>Navigation not article content</nav>
<div class="hero-visual"><img src="/images/hero.jpg"></div>
<article class="news-article"><section class="news-title"><h1 class="article-title">GT7 update</h1><div class="category">GT7</div><time class="publish-date">12/10/2026</time></section>
<ul class="btn-share"><li>Sharing controls</li></ul>
<div class="txt-area"><p>First <strong>important</strong> paragraph<br>Next line <a href="/us/news/related.html">Related article</a></p>
<h2>Cars</h2><ul><li>One car</li><li>Another car</li></ul>
<div class="image-block group"><figure><a class="image-anchor" href="/images/full.jpg"><img src="/images/thumb.jpg"></a><figcaption>Caption one</figcaption></figure><figure><img src="/images/second.jpg" alt="Caption two"></figure></div>
<table><tr><th>Car</th><th>Power</th></tr><tr><td>GT-R</td><td>500</td></tr></table>
<iframe src="https://www.youtube.com/embed/abc_123" title="Trailer"></iframe>
<video><source src="/movies/test.mp4"></video>
<iframe src="https://example.com/interactive" title="Other interactive content"></iframe>
<script>DO NOT RENDER</script><p><a href="javascript:alert(1)">Plain safe text</a></p></div></article></html>''';

class _LiveHttpOverrides extends HttpOverrides {}

final url = Uri.parse('https://www.gran-turismo.com/us/news/test.html');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('video above the editorial body is retained before paragraphs', () {
    final article = parseNewsArticle(
      sample.replaceFirst(
        '<img src="/images/hero.jpg">',
        '<iframe src="https://www.youtube.com/embed/9blO5ol-YBs?rel=0"></iframe>',
      ),
      url,
    );
    expect(article.hero, isNull);
    expect(article.blocks.first.kind, NewsBlockKind.media);
    expect(GtNewsArticle.canEmbed(article.blocks.first.url!), isTrue);
    expect(GtNewsArticle.resolve('https://[broken', url), isNull);
    expect(
      GtNewsArticle.canEmbed(Uri.parse('http://www.youtube.com/embed/test')),
      isFalse,
    );
  });
  test(
    'live official article layouts retain text images and hero video',
    () async {
      final source = HttpOverrides.runWithHttpOverrides(
        () => GtNewsService(),
        _LiveHttpOverrides(),
      );
      addTearDown(source.dispose);
      for (final path in [
        '/us/news/00_3811879.html',
        '/us/gt7/news/00_4188406.html',
        '/us/news/00_1944258.html',
      ]) {
        final article = await source.fetchArticle(
          Uri.https('www.gran-turismo.com', path),
        );
        expect(article.title, isNotEmpty);
        expect(article.blocks, isNotEmpty);
        if (path.endsWith('00_1944258.html')) {
          expect(article.blocks.first.kind, NewsBlockKind.media);
        }
        if (path.endsWith('00_3811879.html')) {
          expect(
            article.blocks.any((b) => b.kind == NewsBlockKind.gallery),
            isTrue,
          );
        }
      }
    },
    tags: 'network',
    skip: 'Opt-in live source check',
  );
  test(
    'preserves ordered editorial content, inline links and captioned gallery',
    () {
      final a = parseNewsArticle(sample, url);
      expect(a.title, 'GT7 update');
      expect(a.hero.toString(), 'https://www.gran-turismo.com/images/hero.jpg');
      expect(a.blocks.first.kind, NewsBlockKind.text);
      expect(
        a.blocks.first.runs.any((r) => r.bold && r.text == 'important'),
        isTrue,
      );
      expect(
        a.blocks.first.runs.any((r) => r.url?.path == '/us/news/related.html'),
        isTrue,
      );
      expect(
        a.blocks
            .where((b) => b.kind == NewsBlockKind.heading)
            .single
            .runs
            .first
            .text,
        'Cars',
      );
      final gallery = a.blocks.firstWhere(
        (b) => b.kind == NewsBlockKind.gallery,
      );
      expect(gallery.images.length, 2);
      expect(gallery.images.first.caption, 'Caption one');
      expect(gallery.images.first.full!.path, '/images/full.jpg');
      expect(
        a.blocks.firstWhere((b) => b.kind == NewsBlockKind.table).rows.last,
        ['GT-R', '500'],
      );
      final all = a.blocks.expand((b) => b.runs).map((r) => r.text).join();
      expect(all, isNot(contains('Navigation')));
      expect(all, isNot(contains('Sharing controls')));
      expect(all, isNot(contains('DO NOT RENDER')));
      expect(a.blocks.last.runs.single.url, isNull);
    },
  );
  test(
    'video sources are explicit and embed policy is limited to known players',
    () {
      final media = parseNewsArticle(
        sample,
        url,
      ).blocks.where((b) => b.kind == NewsBlockKind.media).toList();
      expect(media.length, 3);
      expect(GtNewsArticle.canEmbed(media[0].url!), isTrue);
      expect(GtNewsArticle.canEmbed(media[1].url!, directVideo: true), isTrue);
      expect(GtNewsArticle.canEmbed(media[2].url!), isFalse);
      expect(GtNewsArticle.resolve('javascript:alert(1)', url), isNull);
      expect(GtNewsArticle.resolve('http://example.com/', url), isNull);
      expect(
        GtNewsArticle.isArticle(
          Uri.parse('https://www.gran-turismo.com.evil/us/news/a.html'),
        ),
        isFalse,
      );
      expect(
        GtNewsArticle.isArticle(
          Uri.parse('https://www.gran-turismo.com/us/gt7/news/a.html'),
        ),
        isTrue,
      );
    },
  );
  test('unknown layouts and empty responses fail honestly', () {
    expect(
      () => parseNewsArticle('<h1>Maintenance</h1>', url),
      throwsFormatException,
    );
    expect(
      () => parseNewsArticle(
        '<article><h1>Empty</h1><div class="txt-area"></div></article>',
        url,
      ),
      throwsFormatException,
    );
  });
  test(
    'reader requests reject foreign URLs, errors retry and cache is separate from listing',
    () async {
      SharedPreferences.setMockInitialValues({});
      final settings = AppSettingsService();
      await settings.load();
      var calls = 0, fail = true;
      final source = GtNewsService(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/api/list/')) {
            return http.Response('[]', 200);
          }
          calls++;
          if (fail) return http.Response('offline', 503);
          return http.Response(sample, 200);
        }),
      );
      final repo = GtNewsRepository(source, settings);
      await expectLater(
        repo.article(Uri.parse('https://example.com/a.html')),
        throwsFormatException,
      );
      expect(calls, 0);
      await expectLater(repo.article(url), throwsStateError);
      fail = false;
      final a = await repo.article(url);
      expect((await repo.article(url)), same(a));
      expect(calls, 2);
      await repo.article(url, force: true);
      expect(calls, 3);
      repo.dispose();
      source.dispose();
      settings.dispose();
    },
  );
  test('foreign redirects never trigger a request to another host', () async {
    var count = 0;
    final source = GtNewsService(
      client: MockClient((request) async {
        count++;
        return http.Response(
          '',
          302,
          headers: {'location': 'https://example.com/us/news/test.html'},
        );
      }),
    );
    addTearDown(source.dispose);
    await expectLater(source.fetchArticle(url), throwsFormatException);
    expect(count, 1);
  });
  test('session cache evicts the oldest article after ten entries', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettingsService();
    await settings.load();
    var count = 0;
    final source = GtNewsService(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/api/list/'))
          return http.Response('[]', 200);
        count++;
        return http.Response(sample, 200);
      }),
    );
    final repo = GtNewsRepository(source, settings);
    addTearDown(() {
      repo.dispose();
      source.dispose();
      settings.dispose();
    });
    for (var i = 0; i < 11; i++) {
      await repo.article(url.resolve('article_$i.html'));
    }
    await repo.article(url.resolve('article_10.html'));
    expect(count, 11);
    await repo.article(url.resolve('article_0.html'));
    expect(count, 12);
  });
  test('simultaneous article requests coalesce', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettingsService();
    await settings.load();
    final pending = Completer<http.Response>();
    var count = 0;
    final source = GtNewsService(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/api/list/')) {
          return http.Response('[]', 200);
        }
        count++;
        return pending.future;
      }),
    );
    final repo = GtNewsRepository(source, settings);
    final first = repo.article(url), second = repo.article(url);
    pending.complete(http.Response(sample, 200));
    final values = await Future.wait([first, second]);
    expect(count, 1);
    expect(values[0], same(values[1]));
    repo.dispose();
    source.dispose();
    settings.dispose();
  });
}
