import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show Axis;

part 'figure_study_entries.dart';

/// One reviewed step anchored to the published figure in normalized coordinates.
/// A sweep compares values along one source axis. A path shows direction.
/// An empty path and sweep select a comparison region without inventing movement.
class ApexStudyStep {
  const ApexStudyStep(
    this.region,
    this.ru,
    this.en, {
    this.path = const [],
    this.sweep,
    this.sweepBounds,
    this.oscillates = false,
  });

  final Rect region;
  final String ru;
  final String en;
  final List<Offset> path;
  final Axis? sweep;

  /// Bounds along the chart axis in normalized source-image coordinates.
  final (double, double)? sweepBounds;
  final bool oscillates;
}

abstract final class ApexFigureStudy {
  static List<ApexStudyStep>? forImage(String imageId) => _studies[imageId];

  static Set<String> get imageIds => _studies.keys.toSet();

  static (int, double) sample(int count, double progress) {
    final scaled = progress.clamp(0.0, 1.0) * count;
    final index = math.min(count - 1, scaled.floor());
    return (index, scaled - index);
  }
}
