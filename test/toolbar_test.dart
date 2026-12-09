import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:gt7_companion/models/gt7_user_profile.dart';
import 'package:gt7_companion/models/gt7_stats.dart';
import 'package:gt7_companion/models/gt7_stats_history.dart';
import 'package:gt7_companion/models/telemetry/telemetry_data.dart';
import 'package:gt7_companion/repositories/car_catalog.dart';
import 'package:gt7_companion/repositories/wishlist_repository.dart';
import 'package:gt7_companion/repositories/gt7_auth_repository.dart';
import 'package:gt7_companion/repositories/telemetry_connection_repository.dart';
import 'package:gt7_companion/services/app_settings_service.dart';
import 'package:gt7_companion/services/console_discovery_service.dart';
import 'package:gt7_companion/services/gt7_auth_service.dart';
import 'package:gt7_companion/services/gt7_api_service.dart';
import 'package:gt7_companion/services/music_service.dart';
import 'package:gt7_companion/services/sound_service.dart';
import 'package:gt7_companion/services/telemetry_service.dart';
import 'package:gt7_companion/theme/gt7_theme.dart';
import 'package:gt7_companion/utils/platform_utils.dart';
import 'package:gt7_companion/widgets/adaptive_navbar.dart';
import 'package:gt7_companion/widgets/home/toolbar_player_stats.dart';

class Feed extends TelemetryService {
  TelemetryData? data;
  @override
  TelemetryData? get telemetry => data;
  @override
  bool get isDemo => data != null;
  void send(int id) {
    data = TelemetryData()..carId = id;
    notifyListeners();
  }
}

class Auth extends Gt7AuthService {
  bool signedIn = false;
  int initializations = 0;
  @override
  bool get isAuthenticated => signedIn;
  @override
  Future<void> init() async {
    initializations++;
  }
}

class Api extends Gt7ApiService {
  Api(super.auth);
  Gt7UserProfile? value;
  Gt7Stats? statsValue;
  Gt7StatsHistory? historyValue;
  @override
  Gt7Stats? get fullStats => statsValue;
  @override
  Gt7StatsHistory? get statsHistory => historyValue;
  Completer<void>? gate;
  int fetches = 0;
  @override
  Gt7UserProfile? get profile => value;
  @override
  Future<void> fetchAll() async {
    fetches++;
    await gate?.future;
    notifyListeners();
  }

  @override
  void clear() {
    value = null;
    notifyListeners();
  }
}

Future<(Feed, TelemetryConnectionRepository, Gt7AuthRepositoryImpl, Api)>
pumpToolbar(
  WidgetTester tester,
  double width,
  double scale,
  String locale,
) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    AppSettingsService.autoTelemetryKey: false,
  });
  final settings = AppSettingsService();
  await settings.load();
  final feed = Feed();
  final discovery = ConsoleDiscoveryService();
  final connection = TelemetryConnectionRepository(settings, feed, discovery);
  final catalog = CarCatalog();
  await tester.runAsync(catalog.load);
  final auth = Auth();
  final api = Api(auth);
  final repo = Gt7AuthRepositoryImpl(auth, api);
  final wishlist = WishlistRepository();
  await wishlist.load();
  final music = MusicService(enabled: false),
      sound = SoundService(enabled: false);
  addTearDown(() {
    discovery.dispose();
    settings.dispose();
    feed.dispose();
    catalog.dispose();
    repo.dispose();
    wishlist.dispose();
    api.dispose();
    auth.dispose();
    music.dispose();
    sound.dispose();
  });
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<TelemetryService>.value(value: feed),
        ChangeNotifierProvider<TelemetryConnectionRepository>(
          create: (_) => connection,
        ),
        ChangeNotifierProvider<CarCatalog>.value(value: catalog),
        ChangeNotifierProvider<Gt7AuthRepositoryImpl>.value(value: repo),
        ChangeNotifierProvider<WishlistRepository>.value(value: wishlist),
        ChangeNotifierProvider<MusicService>.value(value: music),
        ChangeNotifierProvider<SoundService>.value(value: sound),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: gt7Theme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const Scaffold(
          appBar: AdaptiveNavBar(topBar: true),
          body: SizedBox(),
        ),
      ),
    ),
  );
  await tester.pump();
  return (feed, connection, repo, api);
}

void main() {
  testWidgets('toolbar background fills the native window controls inset', (
    tester,
  ) async {
    final previous = PlatformUtils.windowInsetsNotifier.value;
    addTearDown(() => PlatformUtils.windowInsetsNotifier.value = previous);
    PlatformUtils.windowInsetsNotifier.value = const EdgeInsets.only(left: 74);
    await pumpToolbar(tester, 1280, 1, 'en');
    final background = tester.getRect(
      find.byKey(const ValueKey('gt-toolbar-background')),
    );
    expect(background.left, 0);
    expect(background.width, 1280);
    expect(background.height, 52);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('gt-menu-button'))).dx,
      greaterThanOrEqualTo(74),
    );
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant({TargetPlatform.macOS}));
  testWidgets(
    'toolbar height follows the platform and text scale',
    (tester) async {
      await pumpToolbar(tester, 390, 1.5, 'en');
      final context = tester.element(find.byType(AdaptiveNavBar));
      final mac = Theme.of(context).platform == TargetPlatform.macOS;
      expect(AdaptiveNavBar.heightFor(context), mac ? 52 : 88);
      final bar = tester.widget<AdaptiveNavBar>(find.byType(AdaptiveNavBar));
      expect(bar.preferredSize.height, mac ? 52 : 72);
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );
  for (final locale in ['en', 'ru']) {
    for (final width in [320.0, 390.0, 844.0, 1280.0, 1920.0]) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          'toolbar $locale fits $width at $scale and shows guest/unknown/live car',
          (tester) async {
            final (feed, connection, repo, api) = await pumpToolbar(
              tester,
              width,
              scale,
              locale,
            );
            expect(find.byKey(const ValueKey('toolbar-car')), findsOneWidget);
            expect(
              find.byKey(const ValueKey('toolbar-player')),
              findsOneWidget,
            );
            connection.phase = ConnectionPhase.demo;
            feed.send(1027);
            await tester.pump();
            expect(find.textContaining('DeLorean').first, findsOneWidget);
            feed.send(987654);
            await tester.pump();
            expect(find.textContaining('987654'), findsOneWidget);
            expect(tester.takeException(), isNull);
            final player = tester.getRect(
              find.byKey(const ValueKey('toolbar-player')),
            );
            expect(player.right, lessThanOrEqualTo(width));
            await tester.pumpWidget(const SizedBox());
          },
          variant: TargetPlatformVariant({TargetPlatform.macOS}),
        );
      }
    }
  }
  testWidgets('GT popup contains My Page and profile block updates on logout', (
    tester,
  ) async {
    final (_, _, repo, api) = await pumpToolbar(tester, 1280, 1, 'en');
    final auth = repo.authService as Auth;
    auth.signedIn = true;
    api.value = Gt7UserProfile.fromJson({
      'nick_name': 'Test Driver',
      'np_online_id': 'DriverID',
      'country_code': 'GB',
    });
    await repo.fetchProfile();
    await tester.pump();
    expect(find.text('Test Driver'), findsNothing);
    expect(find.byKey(const ValueKey('toolbar-collector')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gt-menu-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gt-menu-profile')), findsOneWidget);
    final menuProfile = find.byKey(const ValueKey('gt-menu-profile'));
    expect(
      find.descendant(
        of: menuProfile,
        matching: find.byType(ToolbarPlayerStats),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: menuProfile, matching: find.text('DriverID')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('toolbar-collector')), findsOneWidget);
    expect(find.text('My Page'), findsOneWidget);
    expect(find.text('Test Driver'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gt-menu-close')));
    await tester.pumpAndSettle();
    auth.signedIn = false;
    api.clear();
    await tester.pump();
    expect(find.text('Test Driver'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant({TargetPlatform.macOS}));

  test(
    'Shared profile initialization and refresh coalesce concurrent callers',
    () async {
      final auth = Auth()..signedIn = true;
      final api = Api(auth)..gate = Completer<void>();
      final repo = Gt7AuthRepositoryImpl(auth, api);
      final first = repo.init(), second = repo.init();
      await Future<void>.delayed(Duration.zero);
      final third = repo.fetchProfile();
      expect(auth.initializations, 1);
      expect(api.fetches, 1);
      api.gate!.complete();
      await Future.wait([first, second, third]);
      await repo.fetchProfile();
      expect(api.fetches, 2);
      repo.dispose();
      api.dispose();
      auth.dispose();
    },
  );
}
