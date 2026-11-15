import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../l10n/ui_messages.dart';
import '../../models/telemetry/course_map.dart';
import '../../models/telemetry/telemetry_data.dart';
import '../../models/telemetry/track_trace.dart';
import '../../theme/gt7_theme.dart';
import 'car_plate.dart';
import 'track_map.dart';
import 'telemetry_display.dart' show gt7Count, gt7LapTime;

/// Live telemetry in the three-panel Data Logger layout from GT7.
class TelemetryLogger extends StatefulWidget {
  const TelemetryLogger({
    super.key,
    required this.telemetry,
    this.trace,
    this.course,
  });
  final TelemetryData telemetry;
  final TrackTrace? trace;
  final CourseMap? course;

  @override
  State<TelemetryLogger> createState() => _TelemetryLoggerState();
}

typedef _Sample = ({double time, double speed, double rpm, double? gap});

class _TelemetryLoggerState extends State<TelemetryLogger> {
  final _clock = Stopwatch()..start();
  final _samples = <_Sample>[];
  late _Signals _signals;
  late _SpeedRpm _speedRpm;
  late _LoggerMap _overview;
  late _LoggerMap _drivingLine;
  TrackTrace? _mapTrace;
  int? _mapRevision;
  double? _mapHeading;
  bool _hasMapWidgets = false;

  void _updateMaps() {
    final trace = widget.trace;
    final revision = trace?.revision;
    final heading = trace?.bodyHeading;
    if (_hasMapWidgets &&
        identical(trace, _mapTrace) &&
        widget.course == _overview.course &&
        revision == _mapRevision &&
        heading == _mapHeading) {
      return;
    }
    _hasMapWidgets = true;
    _mapTrace = trace;
    _mapRevision = revision;
    _mapHeading = heading;
    _overview = _LoggerMap(trace: trace, course: widget.course, overview: true);
    _drivingLine = _LoggerMap(trace: trace, course: widget.course);
  }

  int _last = -100;
  ({int packetId, double speed, double rpm, TrackTrace? trace, int? revision})?
  _lastReading;

  void _record() {
    final now = _clock.elapsedMilliseconds;
    if (now - _last < 100) return;
    final data = widget.telemetry;
    final reading = (
      packetId: data.packetId,
      speed: data.speed.isFinite ? data.speed.clamp(0.0, 600.0) : 0.0,
      rpm: data.rpm.isFinite ? data.rpm.clamp(0.0, 25000.0) : 0.0,
      trace: widget.trace,
      revision: widget.trace?.revision,
    );
    if (reading != _lastReading) {
      _last = now;
      _lastReading = reading;
      _samples.add((
        time: now / 1000,
        speed: reading.speed,
        rpm: reading.rpm,
        gap: reading.trace?.deltaToBest(),
      ));
      while (_samples.first.time < now / 1000 - 30) {
        _samples.removeAt(0);
      }
      final snapshot = List<_Sample>.of(_samples, growable: false);
      _signals = _Signals(samples: snapshot);
      _speedRpm = _SpeedRpm(samples: snapshot);
    }
    _updateMaps();
  }

  @override
  void initState() {
    super.initState();
    _record();
  }

  @override
  void didUpdateWidget(covariant TelemetryLogger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.course != widget.course) _updateMaps();
    _record();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final session = _Session(telemetry: widget.telemetry);
      const gap = SizedBox.square(dimension: 6);
      final wide =
          bounds.maxWidth >= 960 &&
          bounds.maxWidth / scale >= 720 &&
          bounds.maxHeight >= 480 * scale;
      if (!wide) {
        return SingleChildScrollView(
          key: const ValueKey('logger-scroll'),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              session,
              gap,
              SizedBox(height: 210 * scale, child: _signals),
              gap,
              SizedBox(height: 280, child: _drivingLine),
              gap,
              SizedBox(height: 220, child: _overview),
              gap,
              SizedBox(height: 240, child: _speedRpm),
            ],
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: (bounds.maxWidth * .205).clamp(220.0, 380.0),
              child: Column(
                children: [
                  session,
                  gap,
                  Expanded(child: _overview),
                ],
              ),
            ),
            gap,
            Expanded(
              child: Column(
                children: [
                  Expanded(flex: 35, child: _signals),
                  gap,
                  Expanded(
                    flex: 65,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _speedRpm),
                        gap,
                        Expanded(child: _drivingLine),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

BoxDecoration _loggerPanel() => BoxDecoration(
  color: const Color(0xFF1B1D1D),
  border: Border.all(color: const Color(0xFF555759)),
  borderRadius: BorderRadius.circular(6),
);

class _PlotTitle extends StatelessWidget {
  const _PlotTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xE6333536),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: gt7Text,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Session extends StatelessWidget {
  const _Session({required this.telemetry});
  final TelemetryData telemetry;
  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('logger-session'),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: gt7SlotA.withValues(alpha: .7)),
      borderRadius: BorderRadius.circular(5),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF254854), Color(0xFF222629)],
        stops: [0, .55],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.telemetryLiveSession,
          style: gt7Caption(color: gt7Text),
        ),
        const SizedBox(height: 8),
        CarPlate(telemetry: telemetry, logger: true),
        const SizedBox(height: 8),
        Container(
          color: gt7SlotA,
          padding: const EdgeInsets.all(8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${context.tr('LAP')} ${gt7Count(telemetry.currentLap, telemetry.totalLaps)}',
                style: gt7Caption(color: const Color(0xFF101719)),
              ),
              Text(
                gt7LapTime(telemetry.lapTimeMs),
                style: gt7Digital(color: const Color(0xFF101719), size: 20),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LoggerMap extends StatefulWidget {
  const _LoggerMap({this.trace, this.course, this.overview = false});
  final TrackTrace? trace;
  final CourseMap? course;
  final bool overview;
  @override
  State<_LoggerMap> createState() => _LoggerMapState();
}

class _LoggerMapState extends State<_LoggerMap> {
  bool _followCar = true;

  @override
  Widget build(BuildContext context) {
    final trace = widget.trace;
    final overview = widget.overview;
    final hasRoute = trace?.hasRoute ?? false;
    return Container(
      key: ValueKey(overview ? 'logger-circuit' : 'logger-trajectory'),
      decoration: _loggerPanel(),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasRoute)
            TrackMap(
              trace: trace!,
              course: widget.course,
              style: TrackMapStyle.logger,
              showGhost: false,
              colorBySpeed: false,
              headingUp: !overview && _followCar,
              headingUpZoom: 2.6,
              padding: 42,
            )
          else
            Center(child: Text(context.tr('COLLECTING…'), style: gt7Caption())),
          Positioned(
            top: 6,
            left: 6,
            right: 6,
            child: Row(
              children: [
                Flexible(
                  child: _PlotTitle(
                    overview
                        ? widget.course?.name ?? context.tr('TRACK MAP')
                        : context.l10n.telemetryTrajectory,
                  ),
                ),
                if (!overview) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: context.tr('TRACK MAP'),
                    onPressed: hasRoute
                        ? () => setState(() => _followCar = !_followCar)
                        : null,
                    icon: Icon(
                      _followCar
                          ? Icons.directions_car_filled_outlined
                          : Icons.map_outlined,
                      size: 18,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Signals extends StatelessWidget {
  const _Signals({required this.samples});
  final List<_Sample> samples;

  @override
  Widget build(BuildContext context) {
    final gap = samples.last.gap;
    return Container(
      key: const ValueKey('logger-signals'),
      decoration: _loggerPanel(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(painter: _SignalPainter(samples)),
                      ),
                      Positioned(
                        top: 6,
                        left: 6,
                        right: 55,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _PlotTitle(context.l10n.telemetrySpeedGap),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 76,
                  color: const Color(0xFF353943),
                  padding: const EdgeInsets.all(8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          context.l10n.telemetrySpeed,
                          style: gt7Caption(size: 8),
                        ),
                        Text(
                          '${samples.last.speed.round()}',
                          style: gt7Digital(size: 28, color: gt7SlotA),
                        ),
                        Text(context.tr('km/h'), style: gt7Caption(size: 8)),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.telemetryLapGap,
                          style: gt7Caption(size: 8),
                        ),
                        Text(
                          gap == null
                              ? '—'
                              : '${gap >= 0 ? '+' : ''}${gap.toStringAsFixed(3)}',
                          style: gt7Digital(
                            size: 18,
                            color: gap == null
                                ? gt7TextMuted
                                : gap > 0
                                ? gt7Warn
                                : gt7SlotA,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalPainter extends CustomPainter {
  _SignalPainter(this.points);
  final List<_Sample> points;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      8,
      38,
      math.max(0, size.width - 52),
      math.max(0, size.height - 60),
    );
    if (rect.isEmpty) return;
    final grid = Paint()
      ..color = const Color(0xFF32383C)
      ..strokeWidth = .6;
    for (var i = 0; i <= 6; i++) {
      final x = rect.left + rect.width * i / 6;
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), grid);
    }
    final maxSpeed = math.max(
      300.0,
      points.fold<double>(0, (m, p) => math.max(m, p.speed)),
    );
    void label(String text, Offset at) {
      final p = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(color: Color(0xFF89949B), fontSize: 8),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(canvas, at);
      p.dispose();
    }

    for (var i = 0; i <= 4; i++) {
      final y = rect.bottom - rect.height * i / 4;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grid);
      label('${(maxSpeed * i / 4).round()}', Offset(rect.right - 22, y - 12));
    }
    canvas.drawRect(
      Rect.fromLTRB(0, rect.bottom, size.width, size.height),
      Paint()..color = const Color(0xFF444647),
    );
    label('-30 s', Offset(rect.left, rect.bottom + 6));
    label('0', Offset(rect.right - 6, rect.bottom + 6));
    if (points.length < 2) return;
    final end = points.last.time;
    void draw(double? Function(_Sample) fraction, Color color) {
      final path = Path();
      var started = false;
      for (final point in points) {
        final value = fraction(point);
        if (value == null) {
          started = false;
          continue;
        }
        final x = rect.right - (end - point.time) / 30 * rect.width;
        final y = rect.bottom - value * rect.height;
        if (started) {
          path.lineTo(x, y);
        } else {
          path.moveTo(x, y);
          started = true;
        }
      }
      canvas.save();
      canvas.clipRect(rect);
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
      canvas.restore();
    }

    final gaps = points.map((p) => p.gap).whereType<double>();
    if (gaps.isNotEmpty) {
      final extent = gaps.fold(1.0, (max, gap) => math.max(max, gap.abs()));
      canvas.drawLine(
        rect.centerLeft,
        rect.centerRight,
        Paint()
          ..color = gt7TextMuted.withValues(alpha: .55)
          ..strokeWidth = .6,
      );
      label('0.0', rect.centerLeft + const Offset(2, -12));
      draw((p) => p.gap == null ? null : .5 - p.gap! / (2 * extent), gt7Text);
    }
    draw((p) => p.speed / maxSpeed, gt7SlotA);
  }

  @override
  bool shouldRepaint(_SignalPainter old) =>
      old.points.length != points.length ||
      old.points.lastOrNull != points.lastOrNull;
}

class _SpeedRpm extends StatelessWidget {
  const _SpeedRpm({required this.samples});
  final List<_Sample> samples;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('logger-speed-rpm'),
    decoration: _loggerPanel(),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _SpeedRpmPainter(samples))),
        Positioned(
          top: 6,
          left: 6,
          right: 32,
          child: Align(
            alignment: Alignment.topLeft,
            child: _PlotTitle(context.tr('SPEED / RPM')),
          ),
        ),
      ],
    ),
  );
}

class _SpeedRpmPainter extends CustomPainter {
  _SpeedRpmPainter(this.samples);
  final List<_Sample> samples;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 64 || size.height <= 65) return;
    final plot = Rect.fromLTRB(12, 34, size.width - 34, size.height - 24);
    final grid = Paint()
      ..color = const Color(0xFF393B3C)
      ..strokeWidth = .7;
    final maxSpeed = samples.fold(
      300.0,
      (max, sample) => math.max(max, sample.speed),
    );
    final maxRpm = samples.fold(
      10000.0,
      (max, sample) => math.max(max, sample.rpm),
    );
    void label(int value, Offset position) {
      final text = TextPainter(
        text: TextSpan(
          text: '$value',
          style: const TextStyle(color: Color(0xFFB0B1B2), fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, position);
      text.dispose();
    }

    for (var i = 0; i <= 5; i++) {
      final x = plot.left + plot.width * i / 5;
      final y = plot.bottom - plot.height * i / 5;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      label((maxSpeed * i / 5).round(), Offset(x - 4, plot.bottom + 4));
      label((maxRpm * i / 5).round(), Offset(plot.right + 3, y - 5));
    }
    final point = Paint()..color = gt7SlotA.withValues(alpha: .5);
    for (final sample in samples) {
      if (!sample.speed.isFinite || !sample.rpm.isFinite) continue;
      canvas.drawCircle(
        Offset(
          plot.left + sample.speed.clamp(0, maxSpeed) / maxSpeed * plot.width,
          plot.bottom - sample.rpm.clamp(0, maxRpm) / maxRpm * plot.height,
        ),
        1.25,
        point,
      );
    }
  }

  @override
  bool shouldRepaint(_SpeedRpmPainter oldDelegate) =>
      samples != oldDelegate.samples;
}
