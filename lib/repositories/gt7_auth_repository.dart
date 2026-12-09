import 'package:flutter/foundation.dart';

import '../models/gt7_user_profile.dart';
import '../models/gt7_stats.dart';
import '../models/gt7_stats_history.dart';
import '../services/gt7_api_service.dart';
import '../services/gt7_auth_service.dart';

/// Repository that coordinates authentication and profile data from the
/// GT7 web API.
///
/// Wraps [Gt7AuthService] (token management) and [Gt7ApiService] (data
/// fetching) behind a single interface consumed by BLoCs and widgets.
abstract class Gt7AuthRepository extends ChangeNotifier {
  bool get isAuthenticated;
  bool get isLoading;
  String? get error;
  Gt7UserProfile? get profile;
  String? get accessToken;

  /// Initialize — load any saved token.
  Future<void> init();

  /// Fetch or refresh the user profile from the GT7 API.
  Future<Gt7UserProfile?> fetchProfile();

  /// Log out and clear all auth state.
  Future<void> logout();
}

class Gt7AuthRepositoryImpl extends Gt7AuthRepository {
  Gt7AuthRepositoryImpl(this._authService, this._apiService) {
    _authService.addListener(_changed);
    _apiService.addListener(_changed);
  }
  DateTime? statsFetchedAt;
  Gt7Stats? get stats => isAuthenticated ? _apiService.fullStats : null;
  Gt7StatsHistory? get statsHistory =>
      isAuthenticated ? _apiService.statsHistory : null;

  /// Missing, old-month and not-yet-refreshed days are unavailable, not zero.
  double? workoutKmAt(DateTime now) {
    final history = statsHistory;
    final fetched = statsFetchedAt;
    if (history == null ||
        fetched == null ||
        fetched.year != now.year ||
        fetched.month != now.month ||
        fetched.day != now.day ||
        history.year != now.year ||
        history.month != now.month ||
        history.drivingDistanceMeters.length < now.day) {
      return null;
    }
    final metres = history.drivingDistanceMeters[now.day - 1];
    return metres < 0 ? null : metres / 1000;
  }

  Future<void>? _initializing;
  Future<Gt7UserProfile?>? _fetching;
  bool _restoring = false;
  String? _restoreError;
  bool _disposed = false;
  void _changed() {
    if (!_disposed) notifyListeners();
  }

  final Gt7AuthService _authService;
  final Gt7ApiService _apiService;

  @override
  bool get isAuthenticated => _authService.isAuthenticated;

  @override
  bool get isLoading =>
      _restoring || _authService.isLoading || _apiService.isLoading;

  @override
  String? get error => _restoreError ?? _authService.error ?? _apiService.error;

  @override
  Gt7UserProfile? get profile => _apiService.profile;

  @override
  String? get accessToken => _authService.accessToken;

  /// The auth service — exposed so the login page can interact with the
  /// WebView and call [Gt7AuthService.extractTokenFromWebView].
  Gt7AuthService get authService => _authService;

  @override
  Future<void> init() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    _restoring = true;
    _restoreError = null;
    _changed();
    try {
      await _authService.init();
      if (_authService.isAuthenticated) await fetchProfile();
    } catch (error) {
      _restoreError = error.toString();
      _initializing = null;
    } finally {
      _restoring = false;
      _changed();
    }
  }

  @override
  Future<Gt7UserProfile?> fetchProfile() => _fetching ??= _fetchProfile();

  Future<Gt7UserProfile?> _fetchProfile() async {
    // Pulls the profile plus sport profile, race records and month history —
    // everything the profile screen renders.
    try {
      final previousHistory = _apiService.statsHistory;
      await _apiService.fetchAll();
      if (_authService.isAuthenticated &&
          (_apiService.error == null ||
              !identical(previousHistory, _apiService.statsHistory))) {
        statsFetchedAt = DateTime.now();
      }
      if (!_authService.isAuthenticated) _apiService.clear();
      _changed();
      return profile;
    } finally {
      _fetching = null;
    }
  }

  @override
  Future<void> logout() async {
    statsFetchedAt = null;
    await _authService.logout();
    _apiService.clear();
    _changed();
  }

  /// Called after a successful WebView login to exchange the session cookie
  /// for an API token.
  ///
  /// Takes no WebView handle: the cookie jar is process-wide, so the exchange
  /// reads JSESSIONID without going through a controller.
  Future<bool> onLoginSuccess() async {
    final ok = await _authService.exchangeSessionForToken();
    if (ok) {
      await fetchProfile();
    }
    _changed();
    return ok;
  }

  @override
  void dispose() {
    _disposed = true;
    _authService.removeListener(_changed);
    _apiService.removeListener(_changed);
    super.dispose();
  }
}
