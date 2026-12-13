import 'dart:math' as math;
import 'dart:ui';

/// Geometry shared by the drawings and their regression tests.
/// Coordinates are in the virtual canvas, not specifications for a real car.
abstract final class ApexFigureGeometry {
  static const discCenter = 320.0;
  static const discHalfWidth = 13.0;
  static const liningOffset = 8.0;
  static const liningWidth = 5.0;

  static double padCenter(double progress, double side) {
    const contact = discHalfWidth + liningOffset + liningWidth / 2;
    return discCenter + side * (61 + (contact - 61) * progress);
  }

  static double camSupport(double angle) {
    final sin = math.sin(angle);
    final cos = math.cos(angle);
    return -16.5 * cos +
        math.sqrt(30 * 30 * sin * sin + 47.5 * 47.5 * cos * cos);
  }

  static (Offset, Offset) solidAxle(
    Offset center,
    double halfTrack,
    double angle,
  ) {
    final axle = Offset(math.cos(angle), math.sin(angle)) * halfTrack;
    return (center - axle, center + axle);
  }

  static double tireSupport(
    double angle,
    double halfWidth,
    double halfHeight,
    double corner,
  ) =>
      (halfWidth - corner) * math.sin(angle).abs() +
      (halfHeight - corner) * math.cos(angle).abs() +
      corner;

  /// The light ray through the centre of a thin lens continues straight.
  static double imageHeight(
    double objectHeight,
    double objectDistance,
    double imageDistance,
  ) => -objectHeight * imageDistance / objectDistance;
  static (Offset, double) sliderCrank(
    double angle,
    double radius,
    double rodLength,
  ) {
    final pin = Offset(radius * math.sin(angle), -radius * math.cos(angle));
    return (pin, pin.dy - math.sqrt(rodLength * rodLength - pin.dx * pin.dx));
  }

  // Each valve opens on its own stroke in this idealized four-stroke cycle.
  static double valveLift(double progress, {required bool intake}) {
    final fraction = intake ? progress * 4 : (progress - .75) * 4;
    if (fraction <= 0 || fraction >= 1) return 0;
    return 15 * math.sin(math.pi * fraction);
  }

  // Angle accumulated for two shafts with equal and opposite offsets.
  static (double, double) differentialAngles(double progress, double split) {
    final carrier = progress * 2 * math.pi;
    final offset = split * carrier;
    return (carrier - offset, carrier + offset);
  }

  /// One forward cycle with maximum clutch engagement at mid-cycle.
  static double clutchEngagement(double progress) =>
      (1 - math.cos(2 * math.pi * progress)) / 2;

  static (double, double) clutchDifferentialAngles(double progress) {
    final cycle = 2 * math.pi * progress;
    final carrier = 4 * cycle;
    final offset = cycle + math.sin(cycle);
    return (carrier - offset, carrier + offset);
  }

  static Offset rotorOrbit(double angle) =>
      Offset(math.cos(3 * angle), math.sin(3 * angle)) * 20;

  static Offset rotorRadius(double angle) =>
      Offset(math.cos(angle), math.sin(angle)) * 103;

  static Offset rotorHousing(double angle) =>
      rotorOrbit(angle) + rotorRadius(angle);

  static Offset rotorFlankControl(double middleAngle) =>
      rotorRadius(middleAngle) * .70;
}

// Piston endpoints correspond to the four thermodynamic processes in each
// Apex figure. Larger y means greater cylinder volume.
enum ApexThermalCycle {
  carnot([115, 160, 230, 180, 115]),
  diesel([229, 117, 155, 229, 229]),
  otto([229, 117, 117, 229, 229]);

  const ApexThermalCycle(this.endpoints);
  final List<double> endpoints;

  double pistonPosition(int stage, double phase) =>
      endpoints[stage] + (endpoints[stage + 1] - endpoints[stage]) * phase;
}
