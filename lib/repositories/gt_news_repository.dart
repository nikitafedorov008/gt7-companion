// START_MODULE_CONTRACT
// PURPOSE: Native official news content, loading and reading within the app shell.
// SCOPE: Official news reader and media only.
// DEPENDS: M-ROUTER, M-LOCALIZATION
// LINKS: M-NEWS-READER, V-M-NEWS-READER
// END_MODULE_CONTRACT
// START_MODULE_MAP
// GtNewsRepository - Feed refresh and bounded session article cache.
// END_MODULE_MAP

import '../models/gt_news_article.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gt_news.dart';
import '../services/app_settings_service.dart';
import '../services/gt_news_service.dart';

class GtNewsRepository extends ChangeNotifier with WidgetsBindingObserver {
  GtNewsRepository(this._source, this._settings) {
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_settingsChanged);
    unawaited(_initialize());
  }
  final GtNewsService _source;
  final AppSettingsService _settings;
  final _articles = <Uri, GtNewsArticle>{};
  final _articleRequests = <Uri, Future<GtNewsArticle>>{};
  Future<GtNewsArticle> article(Uri url, {bool force = false}) {
    final cached = _articles[url];
    if (!force && cached != null) return Future.value(cached);
    return _articleRequests.putIfAbsent(url, () async {
      try {
        final value = await _source.fetchArticle(url);
        if (!_disposed) {
          _articles.remove(url);
          _articles[url] = value;
          if (_articles.length > 10) _articles.remove(_articles.keys.first);
        }
        return value;
      } finally {
        _articleRequests.remove(url);
      }
    });
  }

  List<GtNewsItem> archiveItems = const [];
  bool isArchiveLoading = false, archiveHasMore = true;
  String? archiveError, archiveLanguage;
  String? _archiveLocale;
  int _archivePage = -1, _archiveGeneration = 0;
  Future<void>? _archiveRequest;

  Future<void> loadArchive({bool more = false, bool force = false}) {
    final locale = _settings.effectiveLocale.languageCode;
    if (_disposed) return Future.value();
    if (force || _archiveLocale != locale) {
      _archiveGeneration++;
      _archiveLocale = locale;
      _archiveRequest = null;
      archiveItems = const [];
      archiveLanguage = null;
      archiveError = null;
      _archivePage = -1;
      archiveHasMore = true;
    }
    if (_archiveRequest != null) return _archiveRequest!;
    if ((!more && _archivePage >= 0) || !archiveHasMore) return Future.value();
    final generation = _archiveGeneration;
    final page = _archivePage + 1;
    isArchiveLoading = true;
    archiveError = null;
    _changed();
    final request = _loadArchivePage(locale, page, generation);
    _archiveRequest = request;
    return request;
  }

  Future<void> _loadArchivePage(String locale, int page, int generation) async {
    try {
      final value = await _source.fetchPage(archiveLanguage ?? locale, page);
      if (_disposed || generation != _archiveGeneration) return;
      // Do not mix locales if a later page falls back to English.
      if (page > 0 && value.language != archiveLanguage) {
        throw StateError('Archive source language changed');
      }
      archiveLanguage = value.language;
      final byUrl = {for (final item in archiveItems) item.url: item};
      for (final item in value.items) {
        byUrl[item.url] = item;
      }
      archiveItems = List.unmodifiable(
        byUrl.values.toList()
          ..sort((a, b) => b.published.compareTo(a.published)),
      );
      _archivePage = page;
      archiveHasMore = value.items.length >= 20;
    } catch (failure) {
      if (!_disposed && generation == _archiveGeneration)
        archiveError = failure.toString();
    } finally {
      if (!_disposed && generation == _archiveGeneration) {
        _archiveRequest = null;
        isArchiveLoading = false;
        _changed();
      }
    }
  }

  static const maxAge = Duration(minutes: 30);
  final Map<String, Future<void>> _requests = {};
  String? _language;
  bool _disposed = false;
  GtNewsSnapshot? snapshot;
  bool isLoading = false;
  String? error;
  String get language => _language ?? _settings.effectiveLocale.languageCode;

  Future<void> _initialize() async {
    await _settings.load();
    if (!_disposed) await refresh();
  }

  void _settingsChanged() {
    if (_settings.isLoaded &&
        _settings.effectiveLocale.languageCode != _language) {
      unawaited(refresh());
      if (_archiveLocale != null) unawaited(loadArchive(force: true));
    }
  }

  Future<void> refresh({bool force = false}) {
    if (_disposed) return Future.value();
    final locale = _settings.effectiveLocale.languageCode;
    if (_language != locale) {
      _language = locale;
      snapshot = null;
      error = null;
    }
    return _requests.putIfAbsent(
      locale,
      () => _load(locale, force: force).whenComplete(() {
        _requests.remove(locale);
      }),
    );
  }

  bool _current(String locale) => !_disposed && _language == locale;
  void _changed() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _load(String locale, {required bool force}) async {
    isLoading = true;
    error = null;
    _changed();
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      if (_current(locale) && snapshot == null) {
        final cached = prefs.getString('gt_news_v1_$locale');
        if (cached != null) {
          try {
            snapshot = GtNewsSnapshot.fromJson(
              jsonDecode(cached) as Map<String, dynamic>,
            );
          } catch (_) {
            /* A damaged cache is replaced by the next successful fetch. */
          }
          _changed();
        }
      }
    } catch (_) {
      /* News can still be fetched if local storage is unavailable. */
    }
    try {
      if (!_current(locale)) return;
      final cached = snapshot;
      if (!force &&
          cached != null &&
          DateTime.now().difference(cached.fetchedAt) < maxAge) {
        return;
      }
      final result = await _source.fetch(locale);
      if (_current(locale)) {
        snapshot = result;
        _changed();
      }
      try {
        await prefs?.setString(
          'gt_news_v1_$locale',
          jsonEncode(result.toJson()),
        );
      } catch (_) {
        /* Keep the successfully fetched in-memory snapshot. */
      }
    } catch (failure) {
      if (_current(locale)) error = failure.toString();
    } finally {
      if (_current(locale)) {
        isLoading = false;
        _changed();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_settingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
