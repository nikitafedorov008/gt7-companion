import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/services.dart';

/// A sampled driving line in the same X/Z coordinates as GT7 telemetry.
class CourseMap {
  CourseMap({
    required this.id,
    required this.name,
    required List<Offset> points,
  }) : points = List.unmodifiable(points) {
    bounds = Rect.fromLTRB(
      points.map((point) => point.dx).reduce(math.min),
      points.map((point) => point.dy).reduce(math.min),
      points.map((point) => point.dx).reduce(math.max),
      points.map((point) => point.dy).reduce(math.max),
    );
    for (var i = 0; i < points.length; i++) {
      final start = points[i];
      final end = points[(i + 1) % points.length];
      final lengthSquared = (end - start).distanceSquared;
      // Sparse or incomplete captures can contain gaps. Leave those open.
      if (lengthSquared > 0 && lengthSquared <= 45 * 45) {
        _segments.add(_CourseSegment(start, end, lengthSquared));
      }
    }
  }

  final String id;
  final String name;
  final List<Offset> points;
  late final Rect bounds;
  final _segments = <_CourseSegment>[];

  bool get hasContinuousLoop => _segments.length == points.length;

  late final Path outline = _buildOutline();
  late final Rect outlineBounds = outline.getBounds();

  Path _buildOutline() {
    final path = Path();
    for (var i = 0; i < _segments.length; i++) {
      final segment = _segments[i];
      final previous = _segments[(i - 1) % _segments.length];
      final next = _segments[(i + 1) % _segments.length];
      if (i == 0 || segment.start != previous.end) {
        path.moveTo(segment.start.dx, segment.start.dy);
      }
      final entry = previous.end == segment.start
          ? _handle(previous, segment)
          : segment.vector / 3;
      final exit = segment.end == next.start
          ? _handle(segment, next)
          : segment.vector / 3;
      final first = segment.start + entry;
      final second = segment.end - exit;
      path.cubicTo(
        first.dx,
        first.dy,
        second.dx,
        second.dy,
        segment.end.dx,
        segment.end.dy,
      );
    }
    if (hasContinuousLoop && _segments.isNotEmpty) path.close();
    return path;
  }

  // A shared tangent removes corners at sample points. Keep each handle short
  // near unevenly spaced samples and let it taper at tight reversals.
  static Offset _handle(_CourseSegment incoming, _CourseSegment outgoing) =>
      (incoming.vector / incoming.length + outgoing.vector / outgoing.length) *
      (math.min(incoming.length, outgoing.length) / 6);

  double _distanceTo(Offset position, {Offset? direction, double limit = 30}) {
    if (!bounds.inflate(limit).contains(position)) return double.infinity;
    var best = limit * limit;
    for (final segment in _segments) {
      final relative = position - segment.start;
      if (relative.distanceSquared > (limit + 45) * (limit + 45)) continue;
      final dot = _dot(relative, segment.vector);
      if (direction != null &&
          _dot(direction, segment.vector) < .45 * segment.length) {
        continue;
      }
      final fraction = (dot / segment.lengthSquared).clamp(0.0, 1.0);
      final distance = (relative - segment.vector * fraction).distanceSquared;
      if (distance < best) best = distance;
    }
    return math.sqrt(best);
  }

  bool isNear(Offset position) => _distanceTo(position, limit: 85) < 85;
}

class _CourseSegment {
  _CourseSegment(this.start, this.end, this.lengthSquared)
    : vector = end - start,
      length = math.sqrt(lengthSquared);

  final Offset start;
  final Offset end;
  final Offset vector;
  final double lengthSquared;
  final double length;
}

double _dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;

/// Offline reference lines from GT7 Datalogger Track Data.
class CourseMapCatalog {
  CourseMapCatalog(Iterable<CourseMap> courses)
    : courses = Map.unmodifiable({
        for (final course in courses) course.id: course,
      });

  static Future<CourseMapCatalog>? _bundled;

  static Future<CourseMapCatalog> load() => _bundled ??= rootBundle
      .loadString('assets/tracks/course_maps.json')
      .then(CourseMapCatalog.fromJson);

  factory CourseMapCatalog.fromJson(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    if (data['format'] != 'gt7-datalogger-track-signatures' ||
        data['version'] != 1) {
      throw const FormatException('Unsupported course map format');
    }
    final courses = <CourseMap>[];
    for (final row in data['signatures'] as List<dynamic>) {
      final path = row['path'] as List<dynamic>?;
      if (path == null || path.length < 3) continue;
      final points = [
        for (final pair in path)
          Offset((pair[0] as num).toDouble(), (pair[1] as num).toDouble()),
      ];
      courses.add(
        CourseMap(
          id: row['official_id'] as String,
          name: row['official_name'] as String,
          points: points,
        ),
      );
      final reverse = row['reverse'] as Map<String, dynamic>?;
      if (reverse != null) {
        courses.add(
          CourseMap(
            id: reverse['official_id'] as String,
            name: reverse['official_name'] as String,
            points: points.reversed.toList(),
          ),
        );
      }
    }
    return CourseMapCatalog(courses);
  }

  final Map<String, CourseMap> courses;

  /// Match consecutive, spaced observations. A close runner-up means the car
  /// may still be on a shared section, so leave the layout unresolved.
  CourseMap? identify(List<Offset> positions) {
    if (positions.length < 7) return null;
    final samples = <(Offset, Offset)>[];
    for (var i = 1; i < positions.length; i++) {
      final delta = positions[i] - positions[i - 1];
      if (delta.distanceSquared < 1) continue;
      samples.add((positions[i], delta / delta.distance));
    }
    if (samples.length < 6) return null;

    CourseMap? winner;
    var best = double.infinity;
    var runnerUp = double.infinity;
    for (final course in courses.values) {
      if (!course.bounds.inflate(30).contains(positions.last)) continue;
      var total = 0.0;
      var hits = 0;
      for (final (position, direction) in samples) {
        final distance = course._distanceTo(position, direction: direction);
        total += math.min(distance, 30);
        if (distance < 30) hits++;
      }
      if (hits * 4 < samples.length * 3) continue;
      final score = total / samples.length;
      if (score < best) {
        runnerUp = best;
        best = score;
        winner = course;
      } else if (score < runnerUp) {
        runnerUp = score;
      }
    }
    return best <= 15 && runnerUp - best >= 8 ? winner : null;
  }
}
