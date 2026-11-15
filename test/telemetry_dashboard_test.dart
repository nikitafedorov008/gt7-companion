import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gt7_companion/widgets/telemetry/telemetry_screen.dart';
import 'package:gt7_companion/repositories/track_repository.dart';
import 'package:gt7_companion/widgets/telemetry/g_force_ball.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gt7_companion/l10n/generated/app_localizations.dart';
import 'package:gt7_companion/models/telemetry/telemetry_data.dart';
import 'package:gt7_companion/models/telemetry/track_trace.dart';
import 'package:gt7_companion/repositories/car_catalog.dart';
import 'package:gt7_companion/repositories/track_catalog.dart';
import 'package:gt7_companion/services/telemetry_service.dart';
import 'package:gt7_companion/blocs/throttle_brake_graph/throttle_brake_graph_bloc.dart';
import 'package:gt7_companion/widgets/telemetry/gt7_hud.dart';
import 'package:gt7_companion/widgets/telemetry/gt7_digits.dart';
import 'package:gt7_companion/widgets/telemetry/telemetry_display.dart';
import 'package:gt7_companion/widgets/telemetry/telemetry_logger.dart';
import 'package:gt7_companion/widgets/telemetry/motion_workspace.dart';

TelemetryData packet() => TelemetryData()
  ..packetType = 'C'
  ..speed = 189
  ..rpm = 7250
  ..rpmWarning = 7500
  ..rpmLimiter = 8500
  ..currentGear = 5
  ..fuel = 64
  ..maxFuel = 100
  ..currentLap = 3
  ..totalLaps = 5
  ..currentPos = 1
  ..totalPositions = 20
  ..bestLapTime = 84885
  ..lastLapTime = 85103
  ..lapTimeMs = 84638
  ..tireTempFL = 83
  ..tireTempFR = 84
  ..tireTempRL = 86
  ..tireTempRR = 85
  ..steeringAngle = .2
  ..frontWheelAngleLeft = .2
  ..frontWheelAngleRight = .15;
TrackTrace route() {
  final t = TrackTrace(minStep: .1);
  for (var i = 0; i < 120; i++) {
    t.add(
      packet()
        ..posX = 60 * math.cos(i * .1)
        ..posZ = 60 * math.sin(i * .1)
        ..headingNorth = i * .1
        ..curLapTime = i * .5,
    );
  }
  return t;
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    Size size, {
    bool hud = true,
    bool screen = false,
    String lang = 'en',
    double scale = 1,
    String type = 'C',
    bool withRoute = true,
    int page = 0,
    int suggestedGear = 0,
    TrackTrace? recordedTrace,
    TelemetryData? telemetry,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = TelemetryService();
    final bloc = ThrottleBrakeGraphBloc(service);
    addTearDown(() {
      unawaited(bloc.close());
      unawaited(service.disconnect());
    });
    final data = (telemetry ?? packet())
      ..packetType = type
      ..suggestedGear = suggestedGear;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CarCatalog()),
          ChangeNotifierProvider(create: (_) => TrackCatalog()),
          ChangeNotifierProvider.value(value: service),
          ChangeNotifierProvider(create: (_) => TrackTraceRepository(service)),
          Provider<ThrottleBrakeGraphBloc>(
            create: (_) => bloc,
            dispose: (_, instance) => unawaited(instance.close()),
          ),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: screen
                ? TelemetryScreen(telemetry: data..estTopSpeed = 320)
                : hud
                ? Gt7Hud(
                    telemetry: data,
                    trace: recordedTrace ?? (withRoute ? route() : null),
                    mfdPage: page,
                  )
                : TelemetryDisplay(
                    telemetry: data,
                    trace: withRoute ? route() : null,
                  ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
  }

  testWidgets('Steering dot uses wheel rotation and reaches both HUD edges', (
    tester,
  ) async {
    for (final (angle, edge) in [(math.pi, 3.0), (-math.pi, 397.0)]) {
      await pump(
        tester,
        const Size(1280, 800),
        telemetry: packet()
          ..steeringAngle = angle
          ..frontWheelAngleLeft = 0
          ..frontWheelAngleRight = 0,
      );
      final indicator = find.descendant(
        of: find.byTooltip('STEERING'),
        matching: find.byType(CustomPaint),
      );
      expect(
        tester.renderObject(indicator),
        paints
          ..circle(x: 200, y: 7)
          ..circle(x: edge, y: 7),
      );
    }
  });

  testWidgets('HUD uses the suggested gear from telemetry when available', (
    tester,
  ) async {
    final badge = find.byKey(const ValueKey('hud-recommended-gear'));
    final digits = find.descendant(of: badge, matching: find.byType(Gt7Digits));

    await pump(tester, const Size(1280, 800), suggestedGear: 4);
    expect(tester.widget<Gt7Digits>(digits).value, '4');

    await pump(tester, const Size(1280, 800));
    expect(digits, findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(1280, 800),
    const Size(1920, 1080),
    const Size(390, 844),
    const Size(844, 390),
    const Size(820, 1180),
  ]) {
    for (final hud in [true, false]) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          '${hud ? 'HUD' : 'Logger'} $size scale $scale fits and keeps motion reachable',
          (tester) async {
            await pump(
              tester,
              size,
              hud: hud,
              scale: scale,
              lang: scale == 1 ? 'en' : 'ru',
            );
            expect(tester.takeException(), isNull);
            if (hud) {
              expect(find.byType(Gt7Digits), findsNWidgets(2));
              final speed = tester.getRect(
                find.byKey(const ValueKey('hud-speed')),
              );
              final rpm = tester.getRect(find.byKey(const ValueKey('hud-rpm')));
              expect(speed.width, greaterThan(80));
              expect(speed.right, lessThanOrEqualTo(rpm.left + 1));
              for (final (dial, key) in [
                (speed, 'hud-speed-assists'),
                (rpm, 'hud-rpm-assists'),
              ]) {
                final row = find.byKey(ValueKey(key));
                final lights = tester.getRect(row);
                expect(lights.top, greaterThanOrEqualTo(dial.bottom - .01));
                expect(lights.center.dx, closeTo(dial.center.dx, .01));
                expect(
                  find.descendant(of: row, matching: find.byType(Tooltip)),
                  findsNWidgets(3),
                );
              }
              if (size.width >= 1000 && scale == 1) {
                expect(find.byType(SingleChildScrollView), findsNothing);
                final mfd = tester.getRect(
                  find.byKey(const ValueKey('hud-mfd')),
                );
                expect(mfd.center.dx, greaterThan(speed.center.dx));
                expect(mfd.center.dx, lessThan(rpm.center.dx));
              }
            } else {
              expect(find.byType(TelemetryLogger), findsOneWidget);
              expect(find.byType(MotionWorkspace), findsNothing);
              expect(
                find.byKey(const ValueKey('logger-speed-rpm')),
                findsOneWidget,
              );
              await tester.tap(find.byKey(const ValueKey('logger-details')));
              await tester.pump();
              expect(find.byType(TelemetryLogger), findsNothing);
              expect(find.byType(MotionWorkspace), findsOneWidget);
              expect(tester.takeException(), isNull);
              await tester.tap(find.byKey(const ValueKey('logger-overview')));
              await tester.pump();
              expect(find.byType(TelemetryLogger), findsOneWidget);
            }
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }
  }
  for (final width in [390.0, 1280.0]) {
    for (var page = 0; page < mfdTitles.length; page++) {
      testWidgets('MFD ${mfdTitles[page]} fits at $width', (tester) async {
        await pump(tester, Size(width, 800), page: page);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
  for (final type in ['A', 'B', 'C']) {
    testWidgets('Logger renders packet $type without a route', (tester) async {
      await pump(
        tester,
        const Size(1280, 800),
        hud: false,
        type: type,
        withRoute: false,
      );
      expect(find.byType(MotionWorkspace), findsNothing);
      expect(find.byKey(const ValueKey('logger-circuit')), findsOneWidget);
      expect(find.byKey(const ValueKey('logger-trajectory')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  for (final width in [390.0, 844.0, 1280.0]) {
    testWidgets('Whole telemetry screen at $width preserves shortcuts', (
      tester,
    ) async {
      await pump(tester, Size(width, 844), screen: true, scale: 1.5);
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(tester.widget<Gt7Hud>(find.byType(Gt7Hud)).mfdPage, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      await tester.pumpAndSettle();
      expect(find.byType(TelemetryLogger), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.byType(Gt7Hud), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('MFD lap table and pointer controls cycle through pages', (
    tester,
  ) async {
    await pump(tester, const Size(1280, 800), screen: true);
    final previous = find.byKey(const ValueKey('mfd-previous'));
    final next = find.byKey(const ValueKey('mfd-next'));

    expect(find.text("1'24.885"), findsOneWidget);
    expect(find.text("1'25.103"), findsNWidgets(2));
    expect(find.text("––'––.–––"), findsOneWidget);

    await tester.tap(previous);
    await tester.pump();
    expect(
      tester.widget<Gt7Hud>(find.byType(Gt7Hud)).mfdPage,
      mfdTitles.length - 1,
    );

    await tester.tap(next);
    await tester.pump();
    expect(tester.widget<Gt7Hud>(find.byType(Gt7Hud)).mfdPage, 0);
    expect(find.text("1'24.885"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MFD shows three recent laps once, newest first', (tester) async {
    final trace = TrackTrace();
    for (final (lap, lastMs) in [
      (1, 0),
      (2, 90100),
      (3, 86000),
      (4, 84885),
      (5, 85103),
    ]) {
      trace.add(
        packet()
          ..posX = lap * 10
          ..currentLap = lap
          ..lastLapTime = lastMs,
      );
    }
    await pump(
      tester,
      const Size(390, 844),
      scale: 1.5,
      recordedTrace: trace,
      telemetry: packet()..currentLap = 5,
    );
    final latest = find.text("1'25.103");
    final earliest = find.text("1'26.000");
    expect(latest, findsNWidgets(2)); // Numbered row and LAST.
    expect(find.text("1'24.885"), findsNWidgets(2)); // Numbered row and BEST.
    expect(earliest, findsOneWidget);
    expect(find.text("1'30.100"), findsNothing);
    expect(
      tester.getTopLeft(latest.first).dy,
      lessThan(tester.getTopLeft(earliest).dy),
    );
    expect(find.text('+ 1.115'), findsOneWidget);
    expect(find.text("––'––.–––"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Demo opens with three distinct timed laps and their gaps', (
    tester,
  ) async {
    final service = TelemetryService();
    await service.startDemoTelemetry();
    final initial = service.telemetry!;
    await service.disconnect();
    service.dispose();

    expect(initial.currentLap, 4);
    expect(initial.recentCompletedLaps.map((lap) => lap.number), [3, 2, 1]);
    expect(initial.recentCompletedLaps.first.durationMs, initial.lastLapTime);
    await pump(tester, const Size(1280, 800), telemetry: initial);
    expect(find.text("1'30.742"), findsNWidgets(2));
    expect(find.text("1'28.600"), findsNWidgets(2));
    expect(find.text("1'32.351"), findsOneWidget);
    expect(find.text('+ 2.142'), findsNWidgets(2));
    expect(find.text('+ 0.000'), findsOneWidget);
    expect(find.text('+ 3.751'), findsOneWidget);
    expect(find.text("––'––.–––"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Demo position crosses each lap boundary continuously', (
    tester,
  ) async {
    final service = TelemetryService();
    await service.startDemoTelemetry();
    addTearDown(service.dispose);
    final lapBoundaries = <({int lap, double movement, double expected})>[];
    var previous = service.telemetry!;
    service.addListener(() {
      final current = service.telemetry;
      if (current == null) return;
      if (current.currentLap != previous.currentLap) {
        final movement = Offset(
          current.posX - previous.posX,
          current.posZ - previous.posZ,
        ).distance;
        lapBoundaries.add((
          lap: current.currentLap,
          movement: movement,
          expected: current.speed / 36,
        ));
      }
      previous = current;
    });
    await tester.pump(const Duration(seconds: 240));
    await service.disconnect();
    expect(lapBoundaries.take(3).map((boundary) => boundary.lap), [5, 6, 4]);
    for (final boundary in lapBoundaries) {
      expect(boundary.movement, closeTo(boundary.expected, .2));
    }
  });

  testWidgets('Surface gauge counts matching wheels and handles missing data', (
    tester,
  ) async {
    for (final (codes, value) in [
      ('TTTT', '100%'),
      ('TTTC', '75%'),
      ('TTCC', '50%'),
      ('TCDG', '25%'),
      ('TTT\u0000', '—'),
      ('', '—'),
    ]) {
      await pump(
        tester,
        const Size(390, 844),
        telemetry: packet()..surfaceTypes = codes,
      );
      expect(
        find.byTooltip(
          value == '—'
              ? 'NO SURFACE DATA'
              : 'Share of wheels on the most common surface\n$value',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  test('Recent lap history skips missing times and stops at a lap reset', () {
    final trace = TrackTrace();
    var x = 10.0;
    for (final (lap, lastMs) in [
      (1, 0),
      (2, 90000),
      (3, 0xFFFFFFFF),
      (4, 86000),
      (1, 85000),
      (2, 88000),
    ]) {
      trace.add(
        packet()
          ..posX = x
          ..currentLap = lap
          ..lastLapTime = lastMs,
      );
      x += 10;
      if (lap == 4) {
        expect(trace.recentCompletedLaps(4).map((record) => record.number), [
          3,
          1,
        ]);
      }
    }
    expect(trace.recentCompletedLaps(2), [(number: 1, durationMs: 88000)]);
    trace.clear();
    expect(trace.recentCompletedLaps(2), isEmpty);
  });
  testWidgets('Russian motion captions paint inside the instrument bounds', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 400,
                height: 400,
                child: Center(
                  child: GForceBall(
                    telemetry: packet()
                      ..sway = 9.8
                      ..surge = -4.9,
                    size: 352,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = (await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      try {
        return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      } finally {
        image.dispose();
      }
    }))!;
    Offset? escapedInk;
    for (var y = 0; y < 400 && escapedInk == null; y++) {
      for (var x = 0; x < 400; x++) {
        if ((x < 24 || x >= 376 || y < 24 || y >= 376) &&
            bytes.getUint8((y * 400 + x) * 4 + 3) > 0) {
          escapedInk = Offset(x.toDouble(), y.toDouble());
          break;
        }
      }
    }
    expect(
      escapedInk,
      isNull,
      reason: 'Motion artwork must not paint over adjacent panels',
    );
  });
  for (final error in [null, 'Connection timed out']) {
    testWidgets('Data view without packets / error=$error', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TelemetryDisplay(errorMessage: error)),
        ),
      );
      await tester.pump();
      expect(find.byType(TelemetryLogger), findsNothing);
      expect(
        find.text(error == null ? 'WAITING FOR TELEMETRY' : 'LINK ERROR'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('vector digits expose the number to accessibility', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Gt7Digits('189'))),
    );
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('189'), findsOneWidget);
    handle.dispose();
  });
}
