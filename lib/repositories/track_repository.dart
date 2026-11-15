import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../models/telemetry/course_map.dart';
import '../models/telemetry/track_trace.dart';
import '../services/telemetry_service.dart';

/// Keeps the driven route up to date for whoever wants to draw it.
///
/// GT7 sends a position 60 times a second; the trace thins those into one point
/// every couple of metres, so this listens to [TelemetryService] and forwards
/// every packet. It only notifies when a point was actually recorded, which
/// keeps the map from repainting 60 times a second for nothing.
class TrackTraceRepository extends ChangeNotifier {
  TrackTraceRepository(this._telemetryService) {
    _telemetryService.addListener(_onTelemetry);
    _onTelemetry();
  }

  final TelemetryService _telemetryService;
  final TrackTrace _trace = TrackTrace();
  final _observations = <Offset>[];
  CourseMapCatalog? _catalog;
  CourseMap? _course;
  bool _catalogRequested = false;
  bool _disposed = false;
  int _offCourseSamples = 0;
  int? _lastLap;

  TrackTrace get trace => _trace;
  CourseMap? get course => _course;

  bool get hasRoute => _trace.hasRoute;

  void clear() {
    _trace.clear();
    _resetCourse();
    _lastLap = null;
    notifyListeners();
  }

  void _onTelemetry() {
    final telemetry = _telemetryService.telemetry;
    if (telemetry == null) {
      if (_trace.length != 0) clear();
      return;
    }
    final lap = telemetry.currentLap;
    final previousLap = _lastLap;
    final restartedLap = previousLap != null && lap >= 0 && lap < previousLap;
    if (restartedLap) {
      _trace.clear();
      _resetCourse();
    }
    if (lap >= 0) _lastLap = lap;
    // When the rotation block is a quaternion the body angle is exact, so the
    // drift readout does not have to measure the yaw unit from the drive.
    _trace.exactBodyHeading = telemetry.quaternionHeading;
    final previousLength = _trace.length;
    if (!_trace.add(telemetry)) {
      if (restartedLap) notifyListeners();
      return;
    }
    if (_trace.length <= previousLength) _resetCourse();

    final position = Offset(telemetry.posX, telemetry.posZ);
    if (_observations.isEmpty ||
        (position - _observations.last).distanceSquared >= 12 * 12) {
      _observations.add(position);
      if (_observations.length > 18) _observations.removeAt(0);
      if (!_catalogRequested) unawaited(_loadCatalog());
      _recognizeCourse(position);
    }
    notifyListeners();
  }

  Future<void> _loadCatalog() async {
    _catalogRequested = true;
    try {
      final catalog = await CourseMapCatalog.load();
      if (_disposed) return;
      _catalog = catalog;
      if (_observations.isNotEmpty) {
        _recognizeCourse(_observations.last);
        if (_course != null) notifyListeners();
      }
    } catch (error) {
      debugPrint('Could not load course maps: $error');
    }
  }

  void _recognizeCourse(Offset position) {
    final course = _course;
    if (course != null) {
      _offCourseSamples = course.isNear(position) ? 0 : _offCourseSamples + 1;
      if (_offCourseSamples < 4) return;
      _course = null;
      _offCourseSamples = 0;
    }
    _course = _catalog?.identify(_observations);
  }

  void _resetCourse() {
    _observations.clear();
    _course = null;
    _offCourseSamples = 0;
  }

  @override
  void dispose() {
    _disposed = true;
    _telemetryService.removeListener(_onTelemetry);
    super.dispose();
  }
}
