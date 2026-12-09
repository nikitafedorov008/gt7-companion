import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/gt7_stats_history.dart';
import '../services/gt7_api_service.dart';
import 'gt7_auth_repository.dart';

/// Account-scoped monthly dashboard. Historical reads never mutate live history.
class ProfileDashboardRepository extends ChangeNotifier {
  ProfileDashboardRepository(this.auth, this.api, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    final now = _clock();
    month = DateTime(now.year, now.month);
    auth.addListener(_syncAccount);
    _syncAccount();
    // Only the already-established account may seed this instance. Later
    // account changes must fetch their own history, even while the API still
    // holds the previous account's response during sign-in.
    final current = api.statsHistory;
    if (_account != null && current != null) {
      _cache['${current.year}-${current.month}'] = current;
    }
  }
  final Gt7AuthRepository auth;
  final Gt7ApiService api;
  final DateTime Function() _clock;
  late DateTime month;
  String? _account;
  bool _disposed = false;
  int _epoch = 0;
  final _cache = <String, Gt7StatsHistory>{};
  final _pending = <String, Future<void>>{};
  final _errors = <String, String>{};
  String get _key => '${month.year}-${month.month}';
  Gt7StatsHistory? get history => _cache[_key];
  bool get isLoading => _pending.containsKey('$_epoch/$_account/$_key');
  String? get error => _errors[_key];
  bool get canGoNext {
    final now = _clock();
    return month.isBefore(DateTime(now.year, now.month));
  }

  int get elapsedDays {
    final now = _clock();
    return month.year == now.year && month.month == now.month
        ? now.day
        : DateTime(month.year, month.month + 1, 0).day;
  }

  double? get totalKm => history?.drivingDistanceMeters
      .take(elapsedDays)
      .fold<double>(
        0,
        (total, metres) => total + metres.clamp(0, double.infinity) / 1000,
      );
  double? get averageKm => totalKm == null ? null : totalKm! / elapsedDays;
  int? get completedMarathons => history?.drivingMarathonCount
      .take(elapsedDays)
      .fold<int>(0, (total, count) => total + count);

  void _syncAccount() {
    final id = auth.isAuthenticated ? auth.profile?.userId : null;
    final next = id == null || id.isEmpty ? null : id;
    if (next != _account) {
      _account = next;
      _epoch++;
      _cache.clear();
      _errors.clear();
      final now = _clock();
      month = DateTime(now.year, now.month);
      if (!_disposed) {
        // Authentication can notify during another widget's build.
        scheduleMicrotask(() {
          if (_disposed) return;
          notifyListeners();
          if (_account != null) unawaited(load());
        });
      }
    }
  }

  Future<void> selectMonth(DateTime selected) {
    final now = _clock();
    final target = DateTime(selected.year, selected.month);
    if (target.isAfter(DateTime(now.year, now.month))) return Future.value();
    month = target;
    notifyListeners();
    return load();
  }

  Future<void> load({bool force = false}) {
    final account = _account, selected = month, key = _key;
    if (_disposed || account == null) return Future.value();
    final epoch = _epoch;
    final pendingKey = '$epoch/$account/$key';
    final running = _pending[pendingKey];
    if (running != null) return running;
    if (!force && _cache.containsKey(key)) return Future.value();
    final completion = Completer<void>();
    _pending[pendingKey] = completion.future;
    _errors.remove(key);
    notifyListeners();
    () async {
      try {
        final value = await api.readStatsHistory(
          userId: account,
          year: selected.year,
          month: selected.month,
        );
        if (_disposed || account != _account || epoch != _epoch) return;
        if (value == null) {
          _errors[key] = 'history';
        } else {
          _cache[key] = value;
        }
      } catch (_) {
        if (!_disposed && account == _account && epoch == _epoch) {
          _errors[key] = 'history';
        }
      } finally {
        _pending.remove(pendingKey);
        if (!_disposed && account == _account && epoch == _epoch) {
          notifyListeners();
        }
        completion.complete();
      }
    }();
    return completion.future;
  }

  @override
  void dispose() {
    _disposed = true;
    auth.removeListener(_syncAccount);
    super.dispose();
  }
}
