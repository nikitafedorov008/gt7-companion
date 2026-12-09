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
