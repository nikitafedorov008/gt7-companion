import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/apex/catalog/figure_registry.dart';
import 'package:gt7_companion/widgets/apex/catalog/figure_painter.dart';
import 'package:gt7_companion/widgets/apex/catalog/figure_study_painter.dart';

void main() {
  testWidgets(
    'Catalog figures animate at phone width and all families render on desktop',
    (tester) async {
      final desktopFamilies = <(ApexFigureKind, bool)>{};
      for (final figure in ApexCatalogFigure.values) {
        for (final original in [false, if (figure.study == null) true]) {
          final widths = [
            320.0,
            if (desktopFamilies.add((figure.kind, original))) 960.0,
          ];
          for (final width in widths) {
            final size = Size(width, width / 1.9);
            final studyMode = figure.motion == null ? figure.study : null;
            Future<List<int>> render(double progress) async {
              final recording = ui.PictureRecorder();
              final canvas = Canvas(recording);
              final animation = AlwaysStoppedAnimation(progress);
              final painter = switch (studyMode) {
                final study? => ApexStudyPainter(
                  study,
                  animation,
                  figure.aspectRatio,
                  Colors.blue,
                ),
                null => ApexCatalogPainter(
                  figure: figure,
                  animation: animation,
                  originalAspectRatio: original ? figure.aspectRatio : null,
                  label: (ru, en) => width == 320 ? ru : en,
                ),
              };
              painter.paint(canvas, size);
              final picture = recording.endRecording();
              try {
                final image = await picture.toImage(
                  size.width.ceil(),
                  size.height.ceil(),
                );
                try {
                  return (await image.toByteData())!.buffer.asUint8List();
                } finally {
                  image.dispose();
                }
              } finally {
                picture.dispose();
              }
            }

            await tester.runAsync(() async {
              Future<void> expectMotion(double first, double second) async {
                final initial = await render(first);
                final later = await render(second);
                for (var i = 0; i < initial.length; i++) {
                  if (initial[i] != later[i]) return;
                }
                fail(
                  'No motion for ${figure.imageId} (${figure.kind}), '
                  '$width, original $original, progress $first to $second',
                );
              }

              final study = studyMode;
              if (study == null) {
                await expectMotion(.1, .6);
              } else {
                await expectMotion(.1, .69);
                for (var i = 0; i < study.length; i++) {
                  final step = study[i];
                  if (step.path.isNotEmpty || step.sweep != null) {
                    await expectMotion(
                      (i + .07) / study.length,
                      (i + .38) / study.length,
                    );
                  }
                }
              }
            });
          }
        }
      }
    },
  );
}
