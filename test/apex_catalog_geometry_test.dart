import 'dart:math' as math;
import 'dart:ui' show Path;

import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/apex/catalog/figure_geometry.dart';
import 'package:gt7_companion/models/apex/catalog/figure_registry.dart';

void main() {
  test(
    'Pads reach both disc faces at full application without penetration',
    () {
      for (final side in [-1.0, 1.0]) {
        double clearance(double progress) =>
            (ApexFigureGeometry.padCenter(progress, side) -
                    ApexFigureGeometry.discCenter)
                .abs() -
            ApexFigureGeometry.discHalfWidth -
            ApexFigureGeometry.liningOffset -
            ApexFigureGeometry.liningWidth / 2;
        expect(clearance(0), greaterThan(clearance(.5)));
        expect(clearance(.5), greaterThan(0));
        expect(clearance(1), closeTo(0, 1e-10));
      }
    },
  );

  test('Solid axle retains track width and cam follower meets the lobe', () {
    for (final angle in [0.0, .2, math.pi / 4, math.pi / 2, math.pi]) {
      final (left, right) = ApexFigureGeometry.solidAxle(
        Offset.zero,
        174,
        angle,
      );
      expect((right - left).distance, closeTo(348, 1e-10));
      expect(left + right, Offset.zero);
      final max = List.generate(3600, (i) {
        final point = i * 2 * math.pi / 3600;
        return 30 * math.cos(point) * math.sin(angle) +
            (47.5 * math.sin(point) - 16.5) * math.cos(angle);
      }).reduce(math.max);
      expect(ApexFigureGeometry.camSupport(angle), closeTo(max, .001));
    }
  });

  test('Cycle-specific piston positions respect constant-volume processes', () {
    double travel(ApexThermalCycle cycle, int stage) =>
        cycle.pistonPosition(stage, 1) - cycle.pistonPosition(stage, 0);
    expect(travel(ApexThermalCycle.otto, 1), 0);
    expect(travel(ApexThermalCycle.otto, 3), 0);
    expect(travel(ApexThermalCycle.diesel, 1), greaterThan(0));
    expect(travel(ApexThermalCycle.diesel, 3), 0);
    expect(travel(ApexThermalCycle.carnot, 0), greaterThan(0));
    expect(travel(ApexThermalCycle.carnot, 1), greaterThan(0));
    expect(travel(ApexThermalCycle.carnot, 2), lessThan(0));
    expect(travel(ApexThermalCycle.carnot, 3), lessThan(0));
    for (final cycle in ApexThermalCycle.values) {
      expect(cycle.pistonPosition(0, 0), cycle.pistonPosition(3, 1));
    }
  });

  test('Curved Wankel flanks stay inside the housing through a revolution', () {
    final housing = Path()
      ..addPolygon([
        for (var i = 0; i < 1000; i++)
          ApexFigureGeometry.rotorHousing(i * math.pi / 500),
      ], true);
    for (var phase = 0; phase <= 60; phase++) {
      final angle = phase * 2 * math.pi / 180;
      final center = ApexFigureGeometry.rotorOrbit(angle);
      for (var edge = 0; edge < 3; edge++) {
        final a = angle + edge * 2 * math.pi / 3;
        final first = ApexFigureGeometry.rotorRadius(a);
        final control = ApexFigureGeometry.rotorFlankControl(a + math.pi / 3);
        final last = ApexFigureGeometry.rotorRadius(a + 2 * math.pi / 3);
        for (var i = 1; i < 20; i++) {
          final t = i / 20;
          final u = 1 - t;
          final point =
              center + first * (u * u) + control * (2 * u * t) + last * (t * t);
          expect(housing.contains(point), isTrue, reason: '$phase/$edge/$i');
        }
      }
    }
  });

  test(
    'Directional subjects loop forward, reversible controls can ping-pong',
    () {
      for (final figure in ApexCatalogFigure.values) {
        if ({
          ApexFigureKind.rotary,
          ApexFigureKind.cam,
          ApexFigureKind.piston,
          ApexFigureKind.trajectory,
          ApexFigureKind.cycle,
          ApexFigureKind.flow,
        }.contains(figure.kind)) {
          expect(figure.reversesPlayback, isFalse);
        }
        if (figure.kind == ApexFigureKind.discBrake ||
            figure.kind == ApexFigureKind.focus) {
          expect(figure.reversesPlayback, isTrue);
        }
      }
    },
  );
  test(
    'Tyre support and the optical centre ray follow the drawing geometry',
    () {
      expect(ApexFigureGeometry.tireSupport(0, 26, 82, 13), 82);
      expect(
        ApexFigureGeometry.tireSupport(math.pi / 2, 26, 82, 13),
        closeTo(26, 1e-12),
      );
      expect(
        ApexFigureGeometry.tireSupport(-.24, 26, 82, 13),
        ApexFigureGeometry.tireSupport(.24, 26, 82, 13),
      );
      for (final distance in [107.0, 200.0, 352.0]) {
        final height = ApexFigureGeometry.imageHeight(-44, distance, 96);
        expect(height / 96, closeTo(44 / distance, 1e-12));
      }
    },
  );

  test(
    'Crank rotation preserves connecting rod length at every sampled angle',
    () {
      for (var i = 0; i <= 120; i++) {
        final (pin, piston) = ApexFigureGeometry.sliderCrank(
          i * math.pi / 60,
          22,
          104,
        );
        expect((pin - Offset(0, piston)).distance, closeTo(104, 1e-10));
      }
    },
  );

  test('Ideal intake and exhaust open on separate strokes', () {
    for (var i = 0; i <= 100; i++) {
      final p = i / 100;
      final intake = ApexFigureGeometry.valveLift(p, intake: true);
      final exhaust = ApexFigureGeometry.valveLift(p, intake: false);
      expect(intake, p > 0 && p < .25 ? greaterThan(0) : 0);
      expect(exhaust, p > .75 && p < 1 ? greaterThan(0) : 0);
    }
  });

  test(
    'Clutch releases without reversing either shaft and closes its loop',
    () {
      double gap(double phase) {
        final (left, right) = ApexFigureGeometry.clutchDifferentialAngles(
          phase,
        );
        expect((left + right) / 2, closeTo(phase * 8 * math.pi, 1e-10));
        return right - left;
      }

      final middle = gap(.501) - gap(.499);
      expect(middle, lessThan(gap(.002) - gap(0)));
      expect(middle, lessThan(gap(1) - gap(.998)));
      expect(ApexFigureGeometry.clutchEngagement(0), 0);
      expect(ApexFigureGeometry.clutchEngagement(.5), 1);
      expect(ApexFigureGeometry.clutchEngagement(1), 0);
      for (var i = 1; i <= 100; i++) {
        final (leftBefore, rightBefore) =
            ApexFigureGeometry.clutchDifferentialAngles((i - 1) / 100);
        final (left, right) = ApexFigureGeometry.clutchDifferentialAngles(
          i / 100,
        );
        expect(left, greaterThan(leftBefore));
        expect(right, greaterThan(rightBefore));
      }
      final (left, right) = ApexFigureGeometry.clutchDifferentialAngles(1);
      expect(left / (2 * math.pi), closeTo(3, 1e-10));
      expect(right / (2 * math.pi), closeTo(5, 1e-10));
    },
  );
}
