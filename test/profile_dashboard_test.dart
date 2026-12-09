import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/gt7_stats_history.dart';
import 'package:gt7_companion/models/gt7_user_profile.dart';
import 'package:gt7_companion/repositories/gt7_auth_repository.dart';
import 'package:gt7_companion/repositories/profile_dashboard_repository.dart';
import 'package:gt7_companion/services/gt7_api_service.dart';
import 'package:gt7_companion/services/gt7_auth_service.dart';

class DashboardAuth extends Gt7AuthRepository {
  String? account = 'A';
  @override
  bool get isAuthenticated => account != null;
  @override
  bool get isLoading => false;
  @override
  String? get error => null;
  @override
  String? get accessToken => null;
  @override
  Gt7UserProfile? get profile => account == null
      ? null
      : Gt7UserProfile.fromJson({'user_id': account, 'nick_name': 'Driver'});
  @override
  Future<void> init() async {}
  @override
  Future<Gt7UserProfile?> fetchProfile() async => profile;
  @override
  Future<void> logout() async {
    account = null;
    notifyListeners();
  }

  void login(String id) {
    account = id;
    notifyListeners();
  }
}

class DashboardApi extends Gt7ApiService {
  DashboardApi(super.auth);
  Gt7StatsHistory? current;
  final calls = <String>[];
  final replies = <Completer<Gt7StatsHistory?>>[];
  @override
  Gt7StatsHistory? get statsHistory => current;
  @override
  Future<Gt7StatsHistory?> readStatsHistory({
    required String userId,
    required int year,
    required int month,
  }) {
    calls.add('$userId/$year/$month');
    final pending = Completer<Gt7StatsHistory?>();
    replies.add(pending);
    return pending.future;
  }
}

Gt7StatsHistory history(int month, {int distance = 1000}) =>
    Gt7StatsHistory.fromJson(
      {
        'driving_distance': List.filled(31, distance),
        'driving_marathon_count': [1, 0, 1],
      },
      year: 2026,
      month: month,
    );

void main() {
  late DashboardAuth auth;
  late Gt7AuthService token;
  late DashboardApi api;
  late ProfileDashboardRepository repo;
  setUp(() {
    auth = DashboardAuth();
    token = Gt7AuthService();
    api = DashboardApi(token);
    api.current = history(12);
    repo = ProfileDashboardRepository(
      auth,
      api,
      clock: () => DateTime(2026, 12, 9),
    );
  });
  tearDown(() {
    repo.dispose();
    auth.dispose();
    api.dispose();
    token.dispose();
  });
  test('account switch never adopts previous account API history', () async {
    await Future<void>.delayed(Duration.zero);
    expect(repo.history, same(api.current));
    auth.login('B');
    expect(repo.history, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(api.calls.single, 'B/2026/12');
    api.replies.single.complete(history(12, distance: 3000));
    await repo.load();
    expect(repo.totalKm, 27);
  });

  test(
    'historical months stay separate from toolbar and future months are rejected',
    () async {
      final live = api.current;
      final pending = repo.selectMonth(DateTime(2026, 11));
      expect(api.calls.single, 'A/2026/11');
      expect(repo.isLoading, true);
      api.replies.single.complete(history(11, distance: 2000));
      await pending;
      expect(repo.history!.month, 11);
      expect(identical(api.current, live), true);
      await repo.selectMonth(DateTime(2026, 12));
      expect(repo.history, same(live));
      expect(repo.averageKm, closeTo(1, .001));
      expect(repo.completedMarathons, 2);
      await repo.selectMonth(DateTime(2027, 1));
      expect(repo.month.month, 12);
    },
  );
  test(
    'concurrent month loads coalesce and late months do not replace selection',
    () async {
      final nov = repo.selectMonth(DateTime(2026, 11));
      final again = repo.load();
      expect(identical(nov, again), true);
      final oct = repo.selectMonth(DateTime(2026, 10));
      api.replies[1].complete(history(10));
      await oct;
      api.replies[0].complete(history(11));
      await nov;
      expect(repo.history!.month, 10);
      expect(api.calls.length, 2);
    },
  );
  test('a failed refresh retains cached month and retry can recover', () async {
    final failed = repo.load(force: true);
    api.replies.single.complete(null);
    await failed;
    expect(repo.error, isNotNull);
    expect(repo.history!.month, 12);
    final retry = repo.load(force: true);
    api.replies.last.complete(history(12, distance: 2000));
    await retry;
    expect(repo.error, isNull);
    expect(repo.history!.totalKm, 62);
  });
  test(
    'logout and same-account return reject old in-flight responses',
    () async {
      final old = repo.selectMonth(DateTime(2026, 11));
      await auth.logout();
      expect(repo.history, isNull);
      auth.login('A');
      await Future<void>.delayed(Duration.zero);
      api.replies[0].complete(history(11));
      await old;
      expect(repo.month.month, 12);
      expect(repo.history, isNull);
      expect(repo.isLoading, true);
      expect(api.calls.last, 'A/2026/12');
      api.replies.last.complete(history(12, distance: 3000));
      await repo.load();
      expect(repo.totalKm, 27);
      expect(repo.isLoading, false);
    },
  );
}
