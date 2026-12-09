import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:gt7_companion/models/gt7_stats.dart';
import 'package:gt7_companion/models/gt7_user_profile.dart';
import 'package:gt7_companion/models/gt7_user_stats.dart';
import 'package:gt7_companion/models/gt7_stats_history.dart';
import 'package:gt7_companion/repositories/gt7_auth_repository.dart';
import 'package:gt7_companion/repositories/profile_dashboard_repository.dart';
import 'package:gt7_companion/theme/gt7_theme.dart';
import 'package:gt7_companion/services/gt7_api_service.dart';
import 'package:gt7_companion/widgets/profile/gt7_my_page.dart';
import 'toolbar_test.dart' show Auth, Api;

class PageApi extends Api {
  PageApi(super.auth);
  @override
  Gt7UserStats? get stats =>
      fullStats == null ? null : Gt7UserStats.fromApi(stats: fullStats);
  @override
  Future<Gt7StatsHistory?> readStatsHistory({
    required String userId,
    required int year,
    required int month,
  }) async => Gt7StatsHistory.fromJson(
    {
      'driving_distance': [42000, 110000],
      'driving_marathon_count': [0, 1],
    },
    year: year,
    month: month,
  );
}

Future<ProfileDashboardRepository> pumpPage(
  WidgetTester tester,
  double width,
  double scale,
  String locale, {
  VoidCallback? close,
  Future<bool> Function(Uri)? external,
  bool missing = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final token = Auth()..signedIn = true;
  final api = PageApi(token)
    ..value = Gt7UserProfile.fromJson({
      'user_id': 'fixture-user',
      'nick_name': 'A very long driver nickname',
      'np_online_id': 'fixture-driver',
      'country_code': 'RU',
      'about_me': 'A driver profile from the official API.',
    })
    ..statsValue = missing
        ? null
        : Gt7Stats.fromJson({
            'profile': {'driver_level': 66, 'exp': 99138170, 'license': 5},
            'car_life': {'buy_car_count': 243},
            'driving': {
              'driving_distance': 44853903,
              'driving_time': 547105,
              'average_fuel_consumption': 4648,
            },
            'game_play': {'play_time': 2041304},
          });
  final now = DateTime.now();
  api.historyValue = Gt7StatsHistory.fromJson(
    {
      'driving_distance': [42000, 110000],
    },
    year: now.year,
    month: now.month,
  );
  final auth = Gt7AuthRepositoryImpl(token, api)..statsFetchedAt = now;
  final history = ProfileDashboardRepository(auth, api);
  addTearDown(() {
    history.dispose();
    auth.dispose();
    api.dispose();
    token.dispose();
  });
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<Gt7AuthRepositoryImpl>.value(value: auth),
        ChangeNotifierProvider<Gt7ApiService>.value(value: api),
        ChangeNotifierProvider<ProfileDashboardRepository>.value(
          value: history,
        ),
      ],
      child: MaterialApp(
        theme: gt7Theme(),
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Gt7MyPage(
            onClose: close ?? () {},
            onLogout: () {},
            recentRaces: const Text('DG-Edge results'),
            openExternal: external,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return history;
}

void main() {
  for (final width in [320.0, 390.0, 844.0, 1280.0, 1920.0]) {
    for (final scale in [1.0, 1.5]) {
      for (final locale in ['ru', 'en']) {
        testWidgets(
          'My Page $width $scale $locale: responsive full dashboard and close',
          (tester) async {
            var closed = false;
            await pumpPage(
              tester,
              width,
              scale,
              locale,
              close: () => closed = true,
            );
            expect(tester.takeException(), isNull);
            expect(find.text('DG-Edge results'), findsNothing);
            Future<void> select(String page) async {
              final rail = find.byKey(ValueKey('my-page-nav-$page'));
              if (rail.evaluate().isNotEmpty) {
                await tester.ensureVisible(rail);
                await tester.tap(rail);
              } else {
                await tester.tap(
                  find.byKey(const ValueKey('my-page-navigation')),
                );
                await tester.pumpAndSettle();
                await tester.tap(
                  find.byWidgetPredicate(
                    (w) => w is PopupMenuItem<String> && w.value == page,
                  ),
                );
              }
              await tester.pumpAndSettle();
            }

            await select('races');
            expect(find.text('DG-Edge results'), findsOneWidget);
            expect(find.text('567:01:44'), findsNothing);
            await select('profile');
            expect(find.text('DG-Edge results'), findsNothing);
            expect(find.text('A very long driver nickname'), findsWidgets);
            expect(find.text('567:01:44'), findsNothing);
            final more = find.byKey(const ValueKey('profile-extra-toggle'));
            await tester.scrollUntilVisible(
              more,
              400,
              scrollable: find.descendant(
                of: find.byKey(const ValueKey('my-page-scroll')),
                matching: find.byType(Scrollable),
              ),
            );
            await tester.tap(more);
            await tester.pumpAndSettle();
            await tester.scrollUntilVisible(
              find.text('567:01:44'),
              400,
              scrollable: find.descendant(
                of: find.byKey(const ValueKey('my-page-scroll')),
                matching: find.byType(Scrollable),
              ),
            );
            expect(tester.takeException(), isNull);
            expect(find.text('151:58:25'), findsOneWidget);
            expect(find.text('567:01:44'), findsOneWidget);
            await tester.ensureVisible(more);
            await tester.tap(more);
            await tester.pumpAndSettle();
            expect(find.text('567:01:44'), findsNothing);
            expect(tester.takeException(), isNull);
            await tester.drag(
              find.byKey(const ValueKey('my-page-scroll')),
              const Offset(0, 10000),
            );
            await tester.pumpAndSettle();
            final close = find.byKey(const ValueKey('my-page-close'));
            await tester.ensureVisible(close);
            await tester.tap(close);
            expect(closed, isTrue);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  testWidgets(
    'Month switching keeps toolbar history; official links use actual account',
    (tester) async {
      Uri? opened;
      final history = await pumpPage(
        tester,
        1280,
        1,
        'en',
        external: (uri) async {
          opened = uri;
          return true;
        },
      );
      final context = tester.element(find.byType(Gt7MyPage));
      final live = context.read<Gt7ApiService>().statsHistory;
      await tester.ensureVisible(
        find.byKey(const ValueKey('profile-month-previous')),
      );
      await tester.tap(find.byKey(const ValueKey('profile-month-previous')));
      await tester.pumpAndSettle();
      expect(
        history.month,
        DateTime(DateTime.now().year, DateTime.now().month - 1),
      );
      expect(
        identical(context.read<Gt7ApiService>().statsHistory, live),
        isTrue,
      );
      await tester.tap(find.byKey(const ValueKey('my-page-nav-gallery/All/')));
      await tester.pumpAndSettle();
      expect(
        opened.toString(),
        'https://www.gran-turismo.com/us/gt7/user/mymenu/fixture-user/gallery/All/',
      );
    },
  );
  testWidgets(
    'Desktop statistics retain game heading gutter and right-aligned values',
    (tester) async {
      await pumpPage(tester, 1280, 1, 'en');
      final heading = find.text('Car Life'),
          label = find.text('Cars purchased'),
          value = find.text('243');
      expect(
        (tester.getTopLeft(heading).dy - tester.getTopLeft(label).dy).abs(),
        lessThan(16),
      );
      expect(
        tester.getTopLeft(heading).dx,
        lessThan(tester.getTopLeft(label).dx),
      );
      expect(
        tester.getBottomRight(value).dx,
        greaterThan(tester.getBottomRight(label).dx),
      );
    },
  );

  testWidgets('Missing statistics stays explicitly unavailable', (
    tester,
  ) async {
    await pumpPage(tester, 390, 1, 'en', missing: true);
    expect(
      find.text(tester.element(find.byType(Gt7MyPage)).l10n.myPageUnavailable),
      findsOneWidget,
    );
    expect(find.text('243'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
