import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/router/music_navigator_observer.dart';
import 'package:gt7_companion/router/app_router.dart';
import 'package:gt7_companion/services/music_service.dart';
import 'package:gt7_companion/services/music_player.dart';

class _Player implements MusicPlayer {
  double volume = 0;
  int starts = 0;
  @override
  Future<void> play(String asset, {required double volume}) async {
    starts++;
    this.volume = volume;
  }

  @override
  Future<void> setVolume(double value) async => volume = value;
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
  @override
  void onComplete(void Function() callback) {}
}

void main() {
  testWidgets(
    'real tab navigation, swipe, modal and root page pop keep the visible music policy',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final player = _Player();
      final music = MusicService(player: player, fadeDuration: Duration.zero);
      addTearDown(music.dispose);
      await music.load();
      late TabsRouter tabs;
      final router = RootStackRouter.build(
        routes: [
          AutoRoute(
            initial: true,
            page: PageInfo.builder(
              'Shell',
              builder: (context, _) => AutoTabsRouter.pageView(
                routes: const [HomePageRoute(), TelemetryDetailsScreenRoute()],
                builder: (context, child, _) {
                  tabs = AutoTabsRouter.of(context);
                  return Scaffold(body: child);
                },
              ),
            ),
            children: [
              AutoRoute(
                initial: true,
                page: PageInfo.builder(
                  HomePageRoute.name,
                  builder: (_, _) => const Center(child: Text('Home')),
                ),
              ),
              AutoRoute(
                page: PageInfo.builder(
                  TelemetryDetailsScreenRoute.name,
                  builder: (context, _) => Center(
                    child: TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            const AlertDialog(content: Text('Connection')),
                      ),
                      child: const Text('HUD / Data'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          AutoRoute(
            page: PageInfo.builder(
              'Settings',
              builder: (_, _) => const Scaffold(body: Text('Settings')),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router.config(
            navigatorObservers: () => [
              MusicNavigatorObserver(
                music,
                currentRoute: () => router.topRoute.name,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(player.volume, music.volume);
      tabs.setActiveIndex(1);
      await tester.pumpAndSettle();
      await music.flush();
      expect(player.volume, 0);
      await tester.tap(find.text('HUD / Data'));
      await tester.pumpAndSettle();
      await music.flush();
      expect(player.volume, 0);
      Navigator.of(tester.element(find.text('Connection'))).pop();
      await tester.pumpAndSettle();
      expect(player.volume, 0);
      router.push(const PageRouteInfo('Settings'));
      await tester.pumpAndSettle();
      await music.flush();
      expect(player.volume, music.volume);
      await router.maybePop();
      await tester.pumpAndSettle();
      await music.flush();
      expect(player.volume, 0);
      tabs.setActiveIndex(0);
      await tester.pumpAndSettle();
      await music.flush();
      expect(player.volume, music.volume);
      await tester.drag(find.text('Home'), const Offset(-700, 0));
      await tester.pumpAndSettle();
      await music.flush();
      expect(tabs.activeIndex, 1);
      expect(player.volume, 0);
      expect(player.starts, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
