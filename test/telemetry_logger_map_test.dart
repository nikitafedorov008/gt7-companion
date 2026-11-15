import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/telemetry/telemetry_data.dart';
import 'package:gt7_companion/models/telemetry/track_trace.dart';
import 'package:gt7_companion/widgets/telemetry/track_map.dart';

void main() {
  testWidgets(
    'incremental map matches a fresh map after lap changes and reset',
    (tester) async {
      final trace = TrackTrace(minStep: .1);
      void add(int lap, double x, double z) {
        trace.add(
          TelemetryData()
            ..currentLap = lap
            ..posX = x
            ..posZ = z
            ..speed = 100,
        );
      }

      final boundaryKey = GlobalKey();
      Future<ByteData> render(Key mapKey) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: 180,
                  height: 160,
                  child: TrackMap(
                    key: mapKey,
                    trace: trace,
                    style: TrackMapStyle.logger,
                    colorBySpeed: false,
                    showGhost: false,
                  ),
                ),
              ),
            ),
          ),
        );
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            return await image.toByteData();
          } finally {
            image.dispose();
          }
        }))!;
      }

      const incremental = ValueKey('incremental');
      add(1, 10, 5);
      add(1, 20, 15);
      await render(incremental);
      add(2, 20, 25);
      add(2, 10, 25);
      final updated = await render(incremental);
      final fresh = await render(const ValueKey('fresh'));
      expect(
        updated.buffer.asUint8List(),
        orderedEquals(fresh.buffer.asUint8List()),
      );

      trace.clear();
      add(1, 10, 25);
      add(1, 15, 40);
      final reset = await render(const ValueKey('fresh'));
      final freshAfterReset = await render(incremental);
      expect(
        reset.buffer.asUint8List(),
        orderedEquals(freshAfterReset.buffer.asUint8List()),
      );
    },
  );

  testWidgets('logger trace stays thin at different map zooms', (tester) async {
    final trace = TrackTrace(minStep: .1);
    for (var i = 0; i < 50; i++) {
      trace.add(
        TelemetryData()
          ..currentLap = 1
          ..posX = i * 2.0
          ..posZ = 0
          ..speed = 100,
      );
    }
    Future<int> widthAt(double zoom) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 400,
                height: 300,
                child: TrackMap(
                  trace: trace,
                  headingUp: true,
                  headingUpZoom: zoom,
                  style: TrackMapStyle.logger,
                  showGhost: false,
                  colorBySpeed: false,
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
      var cyan = 0;
      for (var x = 0; x < 400; x++) {
        final p = (240 * 400 + x) * 4;
        final red = bytes.getUint8(p),
            green = bytes.getUint8(p + 1),
            blue = bytes.getUint8(p + 2);
        // rawRgba is premultiplied: detect hue so antialias coverage does not
        // turn a correctly thin cyan line into an apparent empty row.
        if (bytes.getUint8(p + 3) > 30 &&
            red < green * .7 &&
            blue > green * 1.1) {
          cyan++;
        }
      }
      return cyan;
    }

    final normal = await widthAt(1), enlarged = await widthAt(3);
    expect(normal, inInclusiveRange(1, 3));
    expect(enlarged, inInclusiveRange(1, 3));
    expect((normal - enlarged).abs(), lessThanOrEqualTo(1));
  });
}
