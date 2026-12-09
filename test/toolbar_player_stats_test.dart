import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/gt7_stats.dart';
import 'package:gt7_companion/models/gt7_stats_history.dart';
import 'package:gt7_companion/models/gt7_user_profile.dart';
import 'package:gt7_companion/repositories/gt7_auth_repository.dart';
import 'package:gt7_companion/widgets/home/toolbar_player_stats.dart';
import 'toolbar_test.dart' as fixture;

void main() {
  test('workout uses today, rejects stale date and missing days', () async {
    final auth = fixture.Auth()..signedIn = true;
    final api = fixture.Api(auth);
    final repo = Gt7AuthRepositoryImpl(auth, api);
    addTearDown(() {
      repo.dispose();
      api.dispose();
      auth.dispose();
    });
    api.historyValue = Gt7StatsHistory.fromJson(
      {
        'driving_distance': [1234, 42000, 0],
      },
      year: 2026,
      month: 12,
    );
    repo.statsFetchedAt = DateTime(2026, 12, 2);
    expect(repo.workoutKmAt(DateTime(2026, 12, 2)), 42);
    repo.statsFetchedAt = DateTime(2026, 12, 3);
    expect(repo.workoutKmAt(DateTime(2026, 12, 3)), 0);
    expect(repo.workoutKmAt(DateTime(2026, 12, 4)), isNull);
    repo.statsFetchedAt = DateTime(2026, 12, 4);
    expect(repo.workoutKmAt(DateTime(2026, 12, 4)), isNull);
    repo.statsFetchedAt = DateTime(2027, 1, 1);
    expect(repo.workoutKmAt(DateTime(2027, 1, 1)), isNull);
    auth.signedIn = false;
    expect(repo.workoutKmAt(DateTime(2026, 12, 2)), isNull);
    expect(repo.stats, isNull);
  });
  test('workout target clamps zero, partial and completed distance', () {
    expect(workoutProgress(-1), 0);
    expect(workoutProgress(21.0975), closeTo(.5, .00001));
    expect(workoutProgress(42.195), 1);
    expect(workoutProgress(100), 1);
  });
  for (final width in [320.0, 390.0, 844.0, 1280.0]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets(
        'signed-in stats fit $width at $scale',
        (tester) async {
          final (_, _, repo, api) = await fixture.pumpToolbar(
            tester,
            width,
            scale,
            'ru',
          );
          (repo.authService as fixture.Auth).signedIn = true;
          api.value = Gt7UserProfile.fromJson({
            'nick_name': 'Test Driver',
            'np_online_id': 'DriverID',
          });
          api.statsValue = Gt7Stats.fromJson({
            'profile': {'driver_level': 66, 'exp': 99138170},
          });
          final now = DateTime.now();
          api.historyValue = Gt7StatsHistory.fromJson(
            {'driving_distance': List.filled(31, 25000)},
            year: now.year,
            month: now.month,
          );
          await repo.fetchProfile();
          await tester.pump();
          expect(
            find.byKey(const ValueKey('toolbar-collector')),
            findsOneWidget,
          );
          expect(find.text('66'), findsOneWidget);
          expect(find.text('Test Driver'), findsNothing);
          await tester.tap(find.byKey(const ValueKey('gt-menu-button')));
          await tester.pump();
          // The toolbar runner intentionally keeps animating while the drawer
          // opens; await the drawer transition rather than global quiescence.
          await tester.pump(const Duration(milliseconds: 400));
          final menuProfile = find.byKey(const ValueKey('gt-menu-profile'));
          expect(
            find.descendant(
              of: menuProfile,
              matching: find.byType(ToolbarPlayerStats),
            ),
            findsNothing,
          );
          expect(
            find.descendant(
              of: menuProfile,
              matching: find.text('Test Driver'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(of: menuProfile, matching: find.text('DriverID')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
        variant: TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.iOS,
        }),
      );
    }
  }
  testWidgets(
    'runner repaints locally, reduced motion and hidden views stop it',
    (tester) async {
      Widget scene({bool reduced = false, bool visible = true}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: TickerMode(
            enabled: visible,
            child: const Center(
              child: WorkoutRunner(progress: .5, color: Colors.orange),
            ),
          ),
        ),
      );
      await tester.pumpWidget(scene());
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(scene(reduced: true));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(scene(visible: false));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
