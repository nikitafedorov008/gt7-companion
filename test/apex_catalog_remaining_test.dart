import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/apex/catalog/figure_registry.dart';
import 'package:gt7_companion/widgets/apex/apex_illustration.dart';

void main() {
  testWidgets(
    'Narrow reader keeps the frame and paused parameter when modes switch',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final figure = ApexCatalogFigure.values.firstWhere(
        (item) => item.kind == ApexFigureKind.focus,
      );
      Finder control(String name) =>
          find.byKey(ValueKey('apex-$name-${figure.imageId}'));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                ApexIllustrationView.catalog(
                  figure: figure,
                  original: Uri.https(
                    'www.gran-turismo.com',
                    '/images/c/${figure.imageId}.jpg',
                  ),
                  label: (ru, en) => en,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      final originalFrame = tester.getSize(control('frame'));
      await tester.drag(control('angle-slider'), const Offset(45, 0));
      await tester.pump();
      final paused = tester.widget<Text>(control('angle')).data;
      await tester.tap(control('original'));
      await tester.pumpAndSettle();
      expect(control('diagram'), findsOneWidget);
      final zoom = control('diagram-zoom');
      final center = tester.getCenter(zoom);
      final left = await tester.startGesture(center - const Offset(26, 0));
      final right = await tester.startGesture(center + const Offset(26, 0));
      for (var step = 0; step < 4; step++) {
        await left.moveBy(const Offset(-12, 0));
        await right.moveBy(const Offset(12, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final transform = tester.widget<Transform>(
        find.descendant(of: zoom, matching: find.byType(Transform)).first,
      );
      expect(transform.transform.getMaxScaleOnAxis(), greaterThan(1));
      await left.up();
      await right.up();
      await tester.pumpAndSettle();
      expect(tester.getSize(control('frame')), originalFrame);
      expect(tester.widget<Text>(control('angle')).data, paused);
      await tester.tap(control('original'));
      await tester.pumpAndSettle();
      expect(control('original-frame'), findsOneWidget);
      expect(tester.getSize(control('frame')), originalFrame);
      expect(tester.widget<Text>(control('angle')).data, paused);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Damping study steps and original share a frame and progress', (
    tester,
  ) async {
    final figure = ApexCatalogFigure.values.singleWhere(
      (entry) => entry.imageId == 'i1aFzk2zCmO3Fz',
    );
    final study = figure.study!;
    expect(study, hasLength(3));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ApexIllustrationView.catalog(
                figure: figure,
                original: Uri.https(
                  'www.gran-turismo.com',
                  '/images/c/${figure.imageId}.jpg',
                ),
                label: (ru, en) => en,
              ),
            ],
          ),
        ),
      ),
    );
    Finder control(String name) =>
        find.byKey(ValueKey('apex-$name-${figure.imageId}'));
    expect(control('study-frame'), findsOneWidget);
    expect(find.text(study.first.en), findsOneWidget);
    final frame = tester.getSize(control('frame'));
    await tester.ensureVisible(control('study-next'));
    await tester.tap(control('study-next'));
    await tester.pumpAndSettle();
    expect(find.text(study[1].en), findsOneWidget);
    final progress = tester.widget<Slider>(control('angle-slider')).value;
    expect(progress, closeTo(1 / 3, 1e-12));
    await tester.ensureVisible(control('original'));
    await tester.tap(control('original'));
    await tester.pumpAndSettle();
    expect(control('original-frame'), findsOneWidget);
    expect(control('study-caption'), findsNothing);
    expect(tester.getSize(control('frame')), frame);
    expect(tester.widget<Slider>(control('angle-slider')).value, progress);
    await tester.ensureVisible(control('original'));
    await tester.tap(control('original'));
    await tester.pumpAndSettle();
    expect(control('study-frame'), findsOneWidget);
    expect(find.text(study[1].en), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Series hybrid opens a drawn mechanism and retains its pause on returning from the original',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final figure = ApexCatalogFigure.values.singleWhere(
        (entry) => entry.imageId == 'i1jxYF7VfPJtvG',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                ApexIllustrationView.catalog(
                  figure: figure,
                  original: Uri.https(
                    'www.gran-turismo.com',
                    '/images/c/${figure.imageId}.jpg',
                  ),
                  label: (ru, en) => en,
                ),
              ],
            ),
          ),
        ),
      );
      Finder control(String name) =>
          find.byKey(ValueKey('apex-$name-${figure.imageId}'));
      expect(control('diagram'), findsOneWidget);
      expect(control('study-frame'), findsNothing);
      final frame = tester.getSize(control('frame'));
      await tester.ensureVisible(control('angle-slider'));
      await tester.drag(control('angle-slider'), const Offset(54, 0));
      await tester.pump();
      final selected = tester.widget<Slider>(control('angle-slider')).value;
      expect(selected, greaterThan(0));
      await tester.ensureVisible(control('original'));
      await tester.tap(control('original'));
      await tester.pumpAndSettle();
      expect(control('original-frame'), findsOneWidget);
      expect(tester.getSize(control('frame')), frame);
      await tester.ensureVisible(control('original'));
      await tester.tap(control('original'));
      await tester.pumpAndSettle();
      expect(control('diagram'), findsOneWidget);
      expect(tester.widget<Slider>(control('angle-slider')).value, selected);
      expect(tester.takeException(), isNull);
    },
  );
}
