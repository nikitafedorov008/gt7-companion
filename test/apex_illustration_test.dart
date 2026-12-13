import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/widgets/apex/apex_illustration.dart';
import 'package:gt7_companion/widgets/apex/apex_theme.dart';
import 'package:gt7_companion/models/apex/apex_illustration.dart';

void main() {
  Future<void> pumpDiagram(
    WidgetTester tester,
    ApexIllustration type, {
    double width = 390,
    double scale = 1,
    bool reduced = false,
    bool ticker = true,
    ScrollController? scroll,
  }) async {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: apexMagazineTheme(ThemeData.light()),
        builder: (context, child) => TickerMode(enabled: ticker, child: child!),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 1000),
            disableAnimations: reduced,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: ListView(
              controller: scroll,
              children: [
                ApexIllustrationView(
                  key: ValueKey(type.name),
                  diagram: type,
                  original: Uri.parse(
                    'https://www.gran-turismo.com/images/c/${type.imageId}.jpg',
                  ),
                  label: (ru, en) => en,
                ),
                const SizedBox(height: 1800),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  String angleText(WidgetTester tester, ApexIllustration type) => tester
      .widget<Text>(
        find.byKey(ValueKey('apex-angle-${type.name}'), skipOffstage: false),
      )
      .data!;

  for (final type in ApexIllustration.values) {
    testWidgets(
      '${type.name} animates, pauses, resets and fits 320px enlarged text',
      (tester) async {
        await pumpDiagram(tester, type, width: 320, scale: 1.5);
        final initial = angleText(tester, type);
        await tester.pump(const Duration(milliseconds: 700));
        expect(angleText(tester, type), isNot(initial));
        await tester.tap(find.byKey(ValueKey('apex-play-${type.name}')));
        await tester.pump();
        final paused = angleText(tester, type);
        await tester.pump(const Duration(seconds: 1));
        expect(angleText(tester, type), paused);
        await tester.tap(find.byKey(ValueKey('apex-reset-${type.name}')));
        await tester.pump();
        expect(angleText(tester, type), '0.0°');
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'manual angle survives switching between the two modes in the same frame',
    (tester) async {
      const type = ApexIllustration.toe;
      await pumpDiagram(tester, type);
      final slider = find.byKey(const ValueKey('apex-angle-slider-toe'));
      await tester.drag(slider, const Offset(45, 0));
      await tester.pump();
      final manual = angleText(tester, type);
      await tester.pump(const Duration(seconds: 1));
      expect(angleText(tester, type), manual);
      final frameSize = tester.getSize(
        find.byKey(const ValueKey('apex-frame-toe')),
      );
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('apex-original-toe')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('apex-diagram-toe')), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(
        tester.getSize(find.byKey(const ValueKey('apex-frame-toe'))),
        frameSize,
      );
      await tester.tap(find.byKey(const ValueKey('apex-original-toe')));
      await tester.pumpAndSettle();
      expect(angleText(tester, type), manual);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('background and offscreen stop playback and resume on return', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pumpDiagram(tester, ApexIllustration.toe, scroll: scroll);
    await tester.pump(const Duration(milliseconds: 200));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final paused = angleText(tester, ApexIllustration.toe);
    await tester.pump(const Duration(seconds: 1));
    expect(angleText(tester, ApexIllustration.toe), paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(angleText(tester, ApexIllustration.toe), isNot(paused));
    scroll.jumpTo(1200);
    await tester.pump();
    final offscreen = angleText(tester, ApexIllustration.toe);
    await tester.pump(const Duration(seconds: 1));
    expect(angleText(tester, ApexIllustration.toe), offscreen);
    expect(tester.binding.hasScheduledFrame, isFalse);
    scroll.jumpTo(0);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(angleText(tester, ApexIllustration.toe), isNot(offscreen));
  });
  testWidgets(
    'reduced motion disables automatic playback but keeps manual controls',
    (tester) async {
      await pumpDiagram(tester, ApexIllustration.caster, reduced: true);
      final initial = angleText(tester, ApexIllustration.caster);
      await tester.pump(const Duration(seconds: 2));
      expect(angleText(tester, ApexIllustration.caster), initial);
      expect(
        tester
            .widget<TextButton>(find.byKey(const ValueKey('apex-play-caster')))
            .onPressed,
        isNull,
      );
      await tester.drag(
        find.byKey(const ValueKey('apex-angle-slider-caster')),
        const Offset(35, 0),
      );
      await tester.pump();
      expect(angleText(tester, ApexIllustration.caster), isNot(initial));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('mode switching keeps automatic playback running', (
    tester,
  ) async {
    await pumpDiagram(tester, ApexIllustration.toe);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    final before = angleText(tester, ApexIllustration.toe);
    await tester.pump(const Duration(milliseconds: 300));
    expect(angleText(tester, ApexIllustration.toe), isNot(before));
    final switching = angleText(tester, ApexIllustration.toe);
    await tester.tap(find.byKey(const ValueKey('apex-original-toe')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('apex-diagram-toe')), findsOneWidget);
    expect(angleText(tester, ApexIllustration.toe), isNot(switching));
  });
  testWidgets(
    'hidden route ticker stops the diagram without losing its angle',
    (tester) async {
      await pumpDiagram(tester, ApexIllustration.camber);
      await tester.pump(const Duration(milliseconds: 300));
      await pumpDiagram(tester, ApexIllustration.camber, ticker: false);
      final paused = angleText(tester, ApexIllustration.camber);
      await tester.pump(const Duration(seconds: 1));
      expect(angleText(tester, ApexIllustration.camber), paused);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await pumpDiagram(tester, ApexIllustration.camber, ticker: true);
      await tester.pump(const Duration(milliseconds: 300));
      expect(angleText(tester, ApexIllustration.camber), isNot(paused));
    },
  );
  test('only exact verified article and official source images match', () {
    for (final type in ApexIllustration.values) {
      final uri = Uri.parse(
        'https://www.gran-turismo.com/images/c/${type.imageId}.jpg',
      );
      expect(
        ApexIllustration.match('/review_mechanism/suspensions/03', uri),
        type,
      );
      expect(
        ApexIllustration.match('/review_mechanism/suspensions/02', uri),
        isNull,
      );
      expect(
        ApexIllustration.match(
          '/review_mechanism/suspensions/03',
          uri.replace(host: 'example.com'),
        ),
        isNull,
      );
      expect(
        ApexIllustration.match(
          '/review_mechanism/suspensions/03',
          uri.replace(scheme: 'http'),
        ),
        isNull,
      );
    }
    expect(
      ApexIllustration.match('/review_mechanism/suspensions/03', null),
      isNull,
    );
    expect(
      ApexIllustration.match(
        '/review_mechanism/suspensions/03',
        Uri.parse('https://www.gran-turismo.com/images/c/new.jpg'),
      ),
      isNull,
    );
  });
  test('the two drawn toe angles sum to three times the total toe', () {
    const toe = ApexIllustration.toe;
    for (final degrees in [-4.0, 0.0, 4.0]) {
      final included = toe.leftRotation(degrees) - toe.rightRotation(degrees);
      expect(included, closeTo(degrees * 3 * math.pi / 180, 1e-10));
    }
  });
  test('toe and camber have opposite wheel rotations and neutral at zero', () {
    for (final type in ApexIllustration.values) {
      expect(type.leftRotation(0), 0);
      expect(type.rightRotation(2), -type.leftRotation(2));
      expect(type.initial, inInclusiveRange(type.min, type.max));
    }
    expect(ApexIllustration.toe.leftRotation(2), greaterThan(0));
    expect(ApexIllustration.camber.leftRotation(-2), greaterThan(0));
    expect(ApexIllustration.caster.leftRotation(6), greaterThan(0));
    expect(ApexIllustration.steeringAxis.leftRotation(8), greaterThan(0));
  });
}
