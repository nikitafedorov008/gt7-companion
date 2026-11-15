import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import '../services/music_service.dart';
import 'app_router.dart';

/// Follows visible navigation, including cached tabs, swipes and route pops.
/// HUD/data share one telemetry route. Popups do not change its music policy.
class MusicNavigatorObserver extends AutoRouterObserver {
  MusicNavigatorObserver(this._music, {required String Function() currentRoute})
    : _currentRoute = currentRoute;

  final MusicService _music;
  final String Function() _currentRoute;

  void _sync() {
    // Nested routers finish updating their active child after the notification.
    scheduleMicrotask(
      () => unawaited(
        _music.setScreenSuppressed(
          _currentRoute() == TelemetryDetailsScreenRoute.name,
        ),
      ),
    );
  }

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) =>
      _sync();
  @override
  void didChangeTabRoute(TabPageRoute route, TabPageRoute previousRoute) =>
      _sync();
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _sync();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _sync();
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _sync();
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _sync();
}
