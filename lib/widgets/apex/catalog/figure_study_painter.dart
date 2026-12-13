import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../models/apex/catalog/figure_study.dart';

/// Adds study guides to the original without painting over its explanatory detail.
class ApexStudyPainter extends CustomPainter {
  ApexStudyPainter(this.steps, this.progress, this.aspectRatio, this.accent)
    : super(repaint: progress);

  final List<ApexStudyStep> steps;
  final Animation<double> progress;
  final double aspectRatio;
  final Color accent;

  Size? _cachedSize;
  List<PathMetric?> _paths = const [];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final fitted = applyBoxFit(
      BoxFit.contain,
      Size(aspectRatio, 1),
      size,
    ).destination;
    final area = Alignment.center.inscribe(fitted, Offset.zero & size);
    if (_cachedSize != size) {
      _paths = [
        for (final step in steps)
          step.path.isEmpty
              ? null
              : (Path()..addPolygon([
                      for (final point in step.path)
                        Offset(
                          area.left + point.dx * area.width,
                          area.top + point.dy * area.height,
                        ),
                    ], false))
                    .computeMetrics()
                    .first,
      ];
      _cachedSize = size;
    }
    final (index, phase) = ApexFigureStudy.sample(steps.length, progress.value);
    final step = steps[index];
    final rect = Rect.fromLTRB(
      area.left + step.region.left * area.width,
      area.top + step.region.top * area.height,
      area.left + step.region.right * area.width,
      area.top + step.region.bottom * area.height,
    );
    canvas.save();
    canvas.clipRect(area);
    final zone = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(area)
        ..addRRect(zone),
      Paint()..color = Colors.black.withValues(alpha: .12),
    );
    final pen = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(zone, pen..color = accent.withValues(alpha: .8));

    if (step.sweep case final axis?) {
      final (low, high) =
          step.sweepBounds ??
          (axis == Axis.horizontal
              ? (step.region.left, step.region.right)
              : (step.region.top, step.region.bottom));
      final x = area.left + (low + (high - low) * phase) * area.width;
      final y = area.top + (high - (high - low) * phase) * area.height;
      final from = axis == Axis.horizontal
          ? Offset(x, rect.top)
          : Offset(rect.left, y);
      final to = axis == Axis.horizontal
          ? Offset(x, rect.bottom)
          : Offset(rect.right, y);
      final delta = to - from;
      for (double distance = 0; distance < delta.distance; distance += 10) {
        final direction = delta / delta.distance;
        canvas.drawLine(
          from + direction * distance,
          from + direction * math.min(distance + 5, delta.distance),
          pen,
        );
      }
    } else if (_paths[index] case final metric?) {
      final fraction = step.oscillates
          ? (1 - math.cos(phase * 2 * math.pi)) / 2
          : phase;
      final tangent = metric.getTangentForOffset(metric.length * fraction);
      if (tangent != null) {
        final point = tangent.position;
        final direction =
            tangent.vector /
            tangent.vector.distance *
            (step.oscillates && phase > .5 ? -1 : 1);
        final normal = Offset(-direction.dy, direction.dx);
        final arrow = Path()
          ..addPolygon([
            point + direction * 8,
            point - direction * 5 + normal * 4,
            point - direction * 5 - normal * 4,
          ], true);
        canvas.drawPath(
          arrow,
          pen
            ..color = Colors.white
            ..strokeWidth = 3,
        );
        canvas.drawPath(arrow, Paint()..color = accent);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ApexStudyPainter previous) =>
      steps != previous.steps ||
      progress != previous.progress ||
      aspectRatio != previous.aspectRatio ||
      accent != previous.accent;
}
