import 'package:gt7_companion/l10n/ui_messages.dart';
import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/telemetry/telemetry_data.dart';
import '../../models/telemetry/track_trace.dart';
import '../../repositories/track_repository.dart';
import '../../services/telemetry_service.dart';
import 'car_plate.dart';
import 'gt7_digits.dart';
import 'elevation_profile.dart';
import 'hud_course_map.dart';
import 'motion_panel.dart';
import 'surface_codes.dart';
import '../../theme/gt7_theme.dart';
import 'telemetry_display.dart' show GaugeDial, gt7Count, gt7Gear, gt7LapTime;
import 'throttle_brake_graph.dart';

/// A replica of Gran Turismo 7's in-race HUD.
///
/// Reference: the game's own race screen (manual `race/02`, 25 numbered
/// elements) as measured in `docs/reference/gt7-ui-spec.md`. What the game
/// shows, and what this draws:
///
///  * bottom-centre instrument cluster - speedometer left, tachometer right,
///    both with thin white needles (elements 15 / 18);
///  * between them the digital block: rev strip, speed, gear, `MT` (14), with
///    the throttle and brake bars and the brake-pressure bar beside it (19 / 16);
///  * tyre widget with the four tyres and their heat (20);
///  * fuel as an E-F arc inside the speedometer, with the odometer (15);
///  * position, lap, lap list with the fastest lap picked out in purple and the
///    signed gap to the best lap in blue/red (1 / 2 / 5 / 7 / 12);
///  * a rev strip that changes colour at the shift warning (13);
///  * assist pictograms, with ABS and TCS intervention inferred when available.
///
/// Not drawn, because GT7's UDP feed does not carry it: opponents (so no
/// proximity radar, no blindside arcs, no GPS with rivals), tyre wear and
/// compound, track map with rivals, and the remaining assist states.
class Gt7Hud extends StatelessWidget {
  const Gt7Hud({
    super.key,
    required this.telemetry,
    this.trace,
    this.mfdPage = 0,
    this.onMfdPage,
  });

  final TelemetryData telemetry;

  /// The route driven so far, for the TRACK MAP page. Without it that page
  /// explains that it needs a session.
  final TrackTrace? trace;

  /// Which MFD page is showing (see [mfdTitles]).
  final int mfdPage;
  final ValueChanged<int>? onMfdPage;

  @override
  Widget build(BuildContext context) {
    final liveTrace = trace;
    final course = context.watch<TrackTraceRepository?>()?.course;
    return LayoutBuilder(
      builder: (context, bounds) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final wide = bounds.maxWidth >= 1000 && bounds.maxWidth / scale >= 800;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TimingHeader(telemetry: telemetry, trace: trace),
            if (liveTrace != null && liveTrace.hasRoute)
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: wide ? 252 : 174,
                  height: wide && bounds.maxHeight >= 690 ? 130 : 88,
                  child: HudCourseMap(trace: liveTrace, course: course),
                ),
              ),
            const SizedBox(height: 12),
            if (wide)
              Expanded(
                child: _FullCockpit(
                  telemetry: telemetry,
                  trace: trace,
                  page: mfdPage,
                  onPage: onMfdPage,
                ),
              )
            else ...[
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _CentreBlock(
                    key: const ValueKey('hud-digital'),
                    telemetry: telemetry,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: math.min(280, bounds.maxWidth * .55),
                child: Row(
                  children: [
                    Expanded(child: _HudDial(telemetry: telemetry)),
                    Expanded(child: _HudDial(telemetry: telemetry, rpm: true)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _MfdWithPedals(
                    telemetry: telemetry,
                    trace: trace,
                    page: mfdPage,
                    onPage: onMfdPage,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  _TyreWidget(telemetry: telemetry),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _EngineReadouts(
                      telemetry: telemetry,
                      twoColumns: true,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
        // Short/portrait windows reflow and scroll; never shrink the entire HUD.
        if (!wide || bounds.maxHeight < 540 * scale) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SizedBox(height: wide ? 620 * scale : null, child: content),
          );
        }
        return Padding(padding: const EdgeInsets.all(16), child: content);
      },
    );
  }
}

class _FullCockpit extends StatelessWidget {
  const _FullCockpit({
    required this.telemetry,
    required this.page,
    this.trace,
    this.onPage,
  });
  final TelemetryData telemetry;
  final TrackTrace? trace;
  final int page;
  final ValueChanged<int>? onPage;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Row(
      children: [
        Expanded(
          flex: 14,
          child: FittedBox(child: _TyreWidget(telemetry: telemetry)),
        ),
        Expanded(flex: 25, child: _HudDial(telemetry: telemetry)),
        Expanded(
          flex: 40,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: double.infinity,
                  maxHeight: bounds.maxHeight * .3,
                ),
                child: FittedBox(
                  child: _CentreBlock(
                    key: const ValueKey('hud-digital'),
                    telemetry: telemetry,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: bounds.maxHeight * .7 - 10,
                ),
                child: FittedBox(
                  child: _MfdWithPedals(
                    telemetry: telemetry,
                    trace: trace,
                    page: page,
                    onPage: onPage,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(flex: 25, child: _HudDial(telemetry: telemetry, rpm: true)),
        Expanded(
          flex: 14,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _EngineReadouts(telemetry: telemetry),
          ),
        ),
      ],
    ),
  );
}

class _HudDial extends StatelessWidget {
  const _HudDial({required this.telemetry, this.rpm = false});
  final TelemetryData telemetry;
  final bool rpm;
  @override
  Widget build(BuildContext context) {
    final t = telemetry;
    final limiter = t.rpmLimiter > 0 ? t.rpmLimiter.toDouble() : 9000.0;
    return Center(
      child: FittedBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              key: ValueKey(rpm ? 'hud-rpm' : 'hud-speed'),
              dimension: 330,
              child: GaugeDial(
                value: rpm ? t.rpm : t.speed,
                maxValue: rpm ? math.max(limiter, 1000) : 320,
                majorStep: rpm ? 1000 : 40,
                minorPerMajor: 4,
                labelScale: rpm ? .001 : 1,
                unitCaption: rpm ? 'x1000 rpm' : 'km/h',
                height: 330,
                showValue: false,
                framed: false,
                redlineStart: rpm
                    ? (t.rpmWarning > 0
                          ? t.rpmWarning.toDouble()
                          : limiter * .9)
                    : null,
                redlineEnd: rpm ? limiter : null,
                core: rpm
                    ? (t.boost > 0 ? _BoostCore(boost: t.boost) : null)
                    : _FuelCore(
                        ratio: t.maxFuel > 0
                            ? (t.fuel / t.maxFuel).clamp(0.0, 1.0)
                            : 0,
                        isEv: t.isEV,
                      ),
              ),
            ),
            _AssistRow(telemetry: telemetry, rpm: rpm),
          ],
        ),
      ),
    );
  }
}

class _MfdWithPedals extends StatelessWidget {
  const _MfdWithPedals({
    required this.telemetry,
    required this.page,
    this.trace,
    this.onPage,
  });
  final TelemetryData telemetry;
  final TrackTrace? trace;
  final int page;
  final ValueChanged<int>? onPage;
  @override
  Widget build(BuildContext context) => SizedBox(
    key: const ValueKey('hud-mfd'),
    width: 544 + 80 * MediaQuery.textScalerOf(context).scale(1),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _PedalBar(
          brake: true,
          value: telemetry.brake,
          reduction: telemetry.absCut ?? 0,
        ),
        const SizedBox(width: 12),
        _MfdPanel(
          telemetry: telemetry,
          trace: trace,
          page: page,
          onPage: onPage,
        ),
        const SizedBox(width: 12),
        _PedalBar(
          brake: false,
          value: telemetry.throttle,
          reduction: telemetry.tcsCut ?? 0,
        ),
      ],
    ),
  );
}

/// The pages the MFD cycles through - the ones this app actually has data for.
const List<String> mfdTitles = [
  'SESSION BEST',
  'THROTTLE / BRAKE',
  'TYRES',
  'TEMPS & PRESSURES',
  'GEAR RATIOS',
  'SPEED / RPM',
  'STINT',
  'TRACK MAP',
  'MOTION',
  'ELEVATION',
];

// ---------------------------------------------------------------------------
// Timing: position, lap, lap list, delta (elements 1, 2, 5, 7, 12)
// ---------------------------------------------------------------------------

class _TimingHeader extends StatelessWidget {
  const _TimingHeader({required this.telemetry, this.trace});

  final TelemetryData telemetry;

  /// The driven route, which is where the live delta to the fastest lap comes
  /// from.
  final TrackTrace? trace;

  @override
  Widget build(BuildContext context) {
    final best = telemetry.bestLapTime;
    final last = telemetry.lastLapTime;
    final hasBoth = best > 0 && last > 0 && gt7LapTime(best) != '--:--.---';

    // The live delta against this session's fastest lap beats the static
    // last-minus-best number as soon as one lap has been completed: it says
    // what the car is doing *right now*, at this point on the track.
    final live = trace?.deltaToBest();
    final deltaSeconds = live ?? (hasBoth ? (last - best) / 1000.0 : null);
    final liveLabel = live != null;

    final position = Wrap(
      spacing: 22,
      runSpacing: 8,
      children: [
        _ValueBlock(
          label: 'POSITION',
          value: gt7Count(telemetry.currentPos, telemetry.totalPositions),
        ),
        _ValueBlock(
          label: 'LAP',
          value: gt7Count(telemetry.currentLap, telemetry.totalLaps),
        ),
      ],
    );
    final gap = deltaSeconds != null
        ? _DeltaChip(seconds: deltaSeconds, label: liveLabel ? 'LIVE' : null)
        : Text(
            context.tr('NO REFERENCE LAP YET'),
            style: gt7Caption(
              color: gt7TextMuted.withValues(alpha: .55),
              size: 9,
            ),
          );
    final laps = _LapList(best: gt7LapTime(best), last: gt7LapTime(last));
    final car = CarPlate(telemetry: telemetry);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth >= 1000 * scale) {
          return Row(
            children: [
              position,
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(child: car),
                ),
              ),
              gap,
              const SizedBox(width: 26),
              laps,
            ],
          );
        }
        return Wrap(
          spacing: 24,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [position, gap, laps, car],
        );
      },
    );
  }
}

class _ValueBlock extends StatelessWidget {
  const _ValueBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr(label), style: gt7Caption(size: 9)),
        const SizedBox(height: 4),
        Text(context.tr(value), style: gt7Digital(size: 26)),
      ],
    );
  }
}

/// The game's gap readout: blue with a minus when faster than the reference,
/// red with a plus when slower.
class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.seconds, this.label});

  final double seconds;

  /// Set to `LIVE` when the number compares the current lap with the fastest
  /// one at the same distance, rather than last lap with best lap.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final isGain = seconds < 0;
    final color = isGain ? gt7Gain : gt7Warn;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            context.tr(label!),
            style: gt7Caption(
              color: gt7TextMuted.withValues(alpha: 0.7),
              size: 8,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Icon(
          isGain ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          color: color,
          size: 20,
        ),
        Text(
          context.tr(
            '${isGain ? '-' : '+'}${seconds.abs().toStringAsFixed(3)}',
          ),
          style: gt7Digital(size: 18, color: color),
        ),
      ],
    );
  }
}

/// Lap list, with the fastest lap row filled purple - the way the game marks
/// the fastest lap in the timing list.
class _LapList extends StatelessWidget {
  const _LapList({required this.best, required this.last});

  final String best;
  final String last;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _row(context, 'BEST', best, highlight: true),
        const SizedBox(height: 4),
        _row(context, 'LAST', last, highlight: false),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String time, {
    required bool highlight,
  }) {
    return Container(
      width: 240 * MediaQuery.textScalerOf(context).scale(1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: highlight
          ? BoxDecoration(
              color: gt7Best.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(2),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr(label),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: gt7Caption(
                color: highlight ? Colors.white : gt7TextMuted,
                size: 9,
              ),
            ),
          ),

          Text(
            context.tr(time),
            style: gt7Digital(
              size: 15,
              color: highlight ? Colors.white : gt7Text,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The cluster
// ---------------------------------------------------------------------------

/// Element 14: rev strip, speed, gear, transmission, with the pedal bars (19)
/// and the brake-pressure bar (16) below.
const _centrePanelWidth = 400.0;

class _CentreBlock extends StatelessWidget {
  const _CentreBlock({super.key, required this.telemetry});

  final TelemetryData telemetry;

  @override
  Widget build(BuildContext context) {
    final t = telemetry;
    final limiter = t.rpmLimiter > 0 ? t.rpmLimiter.toDouble() : 9000.0;
    final warning = t.rpmWarning > 0 ? t.rpmWarning.toDouble() : limiter * 0.9;
    final recommended = t.suggestedGear;
    final hasRecommendation = recommended >= 1 && recommended <= 14;

    final instruments = SizedBox(
      width: _centrePanelWidth,
      height: 100,
      child: CustomPaint(
        painter: _CentrePanelPainter(),
        foregroundPainter: _RevBar(
          rpm: t.rpm,
          limiter: limiter,
          warning: warning,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 7),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                SizedBox(
                  width: 144 * MediaQuery.textScalerOf(context).scale(1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Gt7Digits(t.speed.toStringAsFixed(0), height: 26),
                      Text(
                        context.tr('km/h'),
                        style: gt7Caption(color: gt7TextMuted, size: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 57,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: Colors.white.withValues(alpha: 0.36),
                ),
                Gt7Digits(gt7Gear(t.currentGear), height: 43),
                const SizedBox(width: 9),
                Column(
                  children: [
                    Container(
                      key: const ValueKey('hud-recommended-gear'),
                      constraints: const BoxConstraints(minWidth: 34),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: hasRecommendation
                            ? gt7Warn
                            : Colors.black.withValues(alpha: .28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      alignment: Alignment.center,
                      child: hasRecommendation
                          ? Gt7Digits(
                              recommended.toString(),
                              height: 21,
                              color: Colors.black,
                            )
                          : const SizedBox(height: 21),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.tr(t.isEV ? 'EV' : 'MT'),
                      style: gt7Caption(size: 10, letterSpacing: 1.0),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SteeringIndicator(telemetry: t),
        instruments,
      ],
    );
  }
}

class _SteeringIndicator extends StatelessWidget {
  const _SteeringIndicator({required this.telemetry});

  final TelemetryData telemetry;

  @override
  Widget build(BuildContext context) {
    final hasWheelRotation = telemetry.steeringAngle.isFinite;
    final angle = hasWheelRotation
        ? telemetry.steeringAngle
        : telemetry.steeringRadians;
    // The broadcast wheel rotation saturates at half a turn. The road-wheel
    // fallback uses a separate display scale because it has a smaller range.
    final range = hasWheelRotation ? math.pi : .65;
    return SizedBox(
      height: 14,
      child: angle == null || !angle.isFinite
          ? null
          : Tooltip(
              message: context.tr('STEERING'),
              child: CustomPaint(
                size: const Size(_centrePanelWidth, 14),
                painter: _SteeringPainter(
                  position: (-angle / range).clamp(-1.0, 1.0),
                ),
              ),
            ),
    );
  }
}

class _SteeringPainter extends CustomPainter {
  const _SteeringPainter({required this.position});

  final double position;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 1.6, Paint()..color = gt7TextMuted);
    canvas.drawCircle(
      center.translate(position * (center.dx - 3), 0),
      2.1,
      Paint()..color = gt7Warn,
    );
  }

  @override
  bool shouldRepaint(_SteeringPainter oldDelegate) =>
      oldDelegate.position != position;
}

// The centre of the rev strip is higher than the ends. The panel follows the
// same parabola so the ticks sit directly on its upper edge.
const _revArchRise = 12.0;
const _revTickHeight = 12.0;

double _revArch(double fraction) {
  final distanceFromCenter = 2 * fraction - 1;
  return _revArchRise * distanceFromCenter * distanceFromCenter;
}

class _CentrePanelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outerTop = _revTickHeight + _revArch(0);
    final path = Path()
      ..moveTo(0, outerTop)
      ..quadraticBezierTo(
        size.width / 2,
        _revTickHeight - _revArchRise,
        size.width,
        outerTop,
      )
      ..lineTo(size.width, size.height * .53)
      ..lineTo(size.width * .88, size.height)
      ..lineTo(size.width * .12, size.height)
      ..lineTo(0, size.height * .53)
      ..close();

    canvas.drawPath(path, Paint()..color = const Color(0xFF212225));
  }

  @override
  bool shouldRepaint(_CentrePanelPainter oldDelegate) => false;
}

class _RevBar extends CustomPainter {
  _RevBar({
    required double rpm,
    required double limiter,
    required double warning,
  }) : filled = ((rpm / limiter).clamp(0.0, 1.0) * _segments).floor(),
       atShiftPoint = rpm >= warning;

  final int filled;
  final bool atShiftPoint;

  static const _segments = 76;
  static const _pink = Color(0xFFFF608C);

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / _segments;
    final activeColor = atShiftPoint ? _pink : gt7Text;
    final ink = Paint()..strokeWidth = step * .49;
    for (var i = 0; i < _segments; i++) {
      final fraction = (i + .5) / _segments;
      final x = size.width * fraction;
      final y = _revArch(fraction);
      ink.color = i < filled ? activeColor : const Color(0xFF393B3F);
      canvas.drawLine(Offset(x, y), Offset(x, y + _revTickHeight), ink);
    }
  }

  @override
  bool shouldRepaint(_RevBar old) =>
      filled != old.filled || atShiftPoint != old.atShiftPoint;
}

class _PedalBar extends StatelessWidget {
  const _PedalBar({
    required this.brake,
    required this.value,
    required this.reduction,
  });

  final bool brake;
  final double value;
  final double reduction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPaint(
          size: const Size(20, 116),
          painter: _PedalPainter(
            level: (value / 100).clamp(0.0, 1.0),
            reduction: reduction,
            brake: brake,
          ),
        ),
        const SizedBox(height: 5),
        Tooltip(
          message: context.tr(brake ? 'BRAKE' : 'THROTTLE'),
          child: CustomPaint(
            size: const Size(16, 12),
            painter: _PedalGlyph(brake: brake),
          ),
        ),
      ],
    );
  }
}

class _PedalPainter extends CustomPainter {
  const _PedalPainter({
    required this.level,
    required this.reduction,
    required this.brake,
  });

  final double level;
  final double reduction;
  final bool brake;

  @override
  void paint(Canvas canvas, Size size) {
    final x = brake ? size.width - 1 : 1.0;
    final edge = brake ? 1.0 : size.width - 1;
    final top = 1.0;
    final bottom = size.height - 1;
    final bracket = Path()
      ..moveTo(edge, top)
      ..lineTo(x, top)
      ..lineTo(x, bottom)
      ..lineTo(edge, bottom)
      ..moveTo(x, size.height / 2)
      ..lineTo(size.width / 2, size.height / 2);
    canvas.drawPath(
      bracket,
      Paint()
        ..color = gt7Text.withValues(alpha: .75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final fillBottom = bottom - 4;
    final height = fillBottom - top - 4;
    final fillTop = fillBottom - height * level;
    final cut = reduction.clamp(0.0, 1.0 - level);
    final fillLeft = brake ? 5.0 : 4.0;
    canvas.drawRect(
      Rect.fromLTRB(fillLeft, fillTop, fillLeft + 8, fillBottom),
      Paint()..color = gt7Text,
    );
    canvas.drawRect(
      Rect.fromLTRB(fillLeft, fillTop - height * cut, fillLeft + 8, fillTop),
      Paint()..color = gt7Warn,
    );
  }

  @override
  bool shouldRepaint(_PedalPainter old) =>
      old.level != level || old.reduction != reduction || old.brake != brake;
}

class _PedalGlyph extends CustomPainter {
  const _PedalGlyph({required this.brake});

  final bool brake;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final stroke = Paint()
      ..color = gt7Text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    if (brake) {
      canvas.drawCircle(center, 3.8, stroke);
      canvas.drawLine(center.translate(-2, 0), center.translate(2, 0), stroke);
      final ring = Rect.fromCircle(center: center, radius: 6);
      canvas.drawArc(ring, -.88, 1.76, false, stroke);
      canvas.drawArc(ring, math.pi - .88, 1.76, false, stroke);
      return;
    }

    for (final side in [-1, 1]) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx + side * 5, 1)
          ..quadraticBezierTo(center.dx + side * 1, 6, center.dx + side * 5, 11)
          ..moveTo(center.dx + side * 1.5, 3)
          ..lineTo(center.dx + side * 1.5, 5),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_PedalGlyph oldDelegate) => oldDelegate.brake != brake;
}

/// Element 15: the fuel arc that lives inside the speedometer.
class _FuelCore extends StatelessWidget {
  const _FuelCore({required this.ratio, required this.isEv});

  final double ratio;
  final bool isEv;

  @override
  Widget build(BuildContext context) {
    final low = !isEv && ratio <= 0.2;
    final color = low ? gt7Warn : gt7Text;

    return Column(
      children: [
        SizedBox(
          width: 112,
          height: 42,
          child: CustomPaint(
            painter: _FuelArcPainter(
              ratio: ratio,
              color: color,
              track: Colors.white.withValues(alpha: 0.14),
            ),
          ),
        ),
        const SizedBox(height: 1),
        SizedBox(
          width: 96,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('E'), style: gt7Caption(size: 9, color: gt7Text)),
              _PumpGlyph(color: color),
              Text(context.tr('F'), style: gt7Caption(size: 9, color: gt7Text)),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          context.tr(isEv ? 'CHARGE' : '${(ratio * 100).toStringAsFixed(0)}%'),
          style: gt7Caption(color: low ? gt7Warn : gt7TextMuted, size: 8),
        ),
      ],
    );
  }
}

/// The fuel-pump pictogram the game prints inside the fuel gauge.
class _PumpGlyph extends StatelessWidget {
  const _PumpGlyph({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(17, 17),
      painter: _PumpPainter(color: color),
    );
  }
}

class _PumpPainter extends CustomPainter {
  _PumpPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Body.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.22, w * 0.46, h * 0.68),
        const Radius.circular(1.5),
      ),
      paint,
    );
    // Window on the body.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.26, h * 0.30, w * 0.30, h * 0.18),
      paint,
    );
    // Nozzle and hose.
    canvas.drawLine(
      Offset(w * 0.64, h * 0.38),
      Offset(w * 0.80, h * 0.38),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.80, h * 0.38),
      Offset(w * 0.80, h * 0.66),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.80, h * 0.66),
      Offset(w * 0.68, h * 0.72),
      paint,
    );
  }

  @override
  bool shouldRepaint(_PumpPainter old) => old.color != color;
}

/// Low-beam pictogram, printed inside the tachometer in the game.
class _FuelArcPainter extends CustomPainter {
  _FuelArcPainter({
    required this.ratio,
    required this.color,
    required this.track,
  });

  final double ratio;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, (size.height - 4) * 2);
    const start = math.pi;
    const sweep = math.pi;

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawArc(
      rect,
      start,
      sweep * ratio.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FuelArcPainter old) =>
      old.ratio != ratio || old.color != color;
}

/// The boost gauge the game draws inside the tachometer on turbo cars.
class _BoostCore extends StatelessWidget {
  const _BoostCore({required this.boost});

  final double boost;

  @override
  Widget build(BuildContext context) {
    // GT7 scales it in x100 kPa, roughly -1 .. +2 bar of boost.
    final value = (boost).clamp(0.0, 2.0);

    return Column(
      children: [
        SizedBox(
          width: 74,
          height: 40,
          child: CustomPaint(
            painter: _BoostPainter(
              value: value,
              max: 2,
              color: gt7SlotA,
              track: Colors.white.withValues(alpha: 0.14),
            ),
          ),
        ),
        Text(
          context.tr('BOOST ${value.toStringAsFixed(1)}'),
          style: gt7Caption(color: gt7TextMuted, size: 8),
        ),
      ],
    );
  }
}

class _BoostPainter extends CustomPainter {
  _BoostPainter({
    required this.value,
    required this.max,
    required this.color,
    required this.track,
  });

  final double value;
  final double max;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, (size.height - 4) * 2);
    const start = math.pi;
    const sweep = math.pi;
    final center = Offset(size.width / 2, size.height - 2);
    final ratio = (value / max).clamp(0.0, 1.0);

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawArc(
      rect,
      start,
      sweep * ratio,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    final angle = start + sweep * ratio;
    final direction = Offset(math.cos(angle), math.sin(angle));
    canvas.drawLine(
      center,
      center + direction * (size.width / 2 - 4),
      Paint()
        ..color = gt7Text
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_BoostPainter old) =>
      old.value != value || old.color != color;
}

/// Surface gauge and four temperature readouts in wheel order.
class _TyreWidget extends StatelessWidget {
  const _TyreWidget({required this.telemetry});

  final TelemetryData telemetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SurfaceGauge(surfaceTypes: telemetry.surfaceTypes),
        const SizedBox(width: 9),
        Column(
          children: [
            _TyreBlock(label: 'FL', temperature: telemetry.tireTempFL),
            const SizedBox(height: 6),
            _TyreBlock(label: 'RL', temperature: telemetry.tireTempRL),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: CustomPaint(size: Size(49, 88), painter: _CarBodyPainter()),
        ),
        Column(
          children: [
            _TyreBlock(label: 'FR', temperature: telemetry.tireTempFR),
            const SizedBox(height: 6),
            _TyreBlock(label: 'RR', temperature: telemetry.tireTempRR),
          ],
        ),
      ],
    );
  }
}

class _SurfaceGauge extends StatelessWidget {
  const _SurfaceGauge({required this.surfaceTypes});

  final String surfaceTypes;

  @override
  Widget build(BuildContext context) {
    final count = gt7SharedSurfaceWheelCount(surfaceTypes);
    return Tooltip(
      message: count == null
          ? context.l10n.uiNoSurfaceData
          : '${context.l10n.hudSharedSurfaceHint}\n${count * 25}%',
      child: CustomPaint(
        size: const Size(34, 62),
        painter: _SurfaceScalePainter(level: count ?? 0),
      ),
    );
  }
}

class _SurfaceScalePainter extends CustomPainter {
  const _SurfaceScalePainter({required this.level});

  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 1.0;
    final bottom = size.height - 1;
    final rail = size.width - 1;
    final quarter = (bottom - top) / 4;
    final stroke = Paint()
      ..color = gt7Text.withValues(alpha: .72)
      ..strokeWidth = 1;

    canvas.drawLine(Offset(rail, top), Offset(rail, bottom), stroke);
    for (var division = 0; division <= 4; division++) {
      final y = top + division * quarter;
      final length = division == 0 || division == 4 ? 15.0 : 8.0;
      canvas.drawLine(Offset(rail - length, y), Offset(rail, y), stroke);
    }

    if (level > 0) {
      const inset = 2.0;
      canvas.drawRect(
        Rect.fromLTRB(
          rail - 12,
          bottom - inset - (bottom - top - 2 * inset) * level / 4,
          rail - 6,
          bottom - inset,
        ),
        Paint()..color = gt7Text,
      );
    }

    final middle = size.height / 2;
    final tyre = Path()
      ..moveTo(4, middle - 6)
      ..quadraticBezierTo(0, middle - 2, 2, middle + 3)
      ..lineTo(4, middle + 3)
      ..lineTo(4, middle + 5)
      ..lineTo(11, middle + 5)
      ..lineTo(11, middle + 3)
      ..lineTo(13, middle + 3)
      ..quadraticBezierTo(15, middle - 2, 11, middle - 6);
    final symbol = Paint()
      ..color = gt7Text
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4;
    canvas.drawPath(tyre, symbol);
    canvas.drawLine(
      Offset(6, middle + 1),
      Offset(9, middle - 3),
      symbol..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(_SurfaceScalePainter oldDelegate) =>
      oldDelegate.level != level;
}

class _CarBodyPainter extends CustomPainter {
  const _CarBodyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..moveTo(8, 13)
      ..quadraticBezierTo(10, 3, 24.5, 3)
      ..quadraticBezierTo(39, 3, 41, 13)
      ..lineTo(40, 29)
      ..lineTo(36, 40)
      ..lineTo(36, 61)
      ..lineTo(41, 71)
      ..lineTo(40, 79)
      ..quadraticBezierTo(38, 85, 24.5, 85)
      ..quadraticBezierTo(11, 85, 9, 79)
      ..lineTo(8, 71)
      ..lineTo(13, 61)
      ..lineTo(13, 40)
      ..lineTo(9, 29)
      ..close();
    final edge = Paint()
      ..color = gt7Text.withValues(alpha: .62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(outline, Paint()..color = const Color(0xFF27292C));
    canvas.drawPath(outline, edge);

    final glass = Paint()..color = gt7Text.withValues(alpha: .40);
    canvas.drawPath(
      Path()
        ..moveTo(13, 24)
        ..quadraticBezierTo(24.5, 16, 36, 24)
        ..lineTo(32, 35)
        ..quadraticBezierTo(24.5, 31, 17, 35)
        ..close()
        ..moveTo(16, 65)
        ..quadraticBezierTo(24.5, 70, 33, 65)
        ..lineTo(37, 74)
        ..quadraticBezierTo(24.5, 80, 12, 74)
        ..close(),
      glass,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 38, 15, 23),
        const Radius.circular(5),
      ),
      glass,
    );
    for (final y in [22.0, 69.0]) {
      for (final side in [-1, 1]) {
        canvas.drawPath(
          Path()
            ..moveTo(24.5 + side * 16, y)
            ..lineTo(24.5 + side * 22, y - 4)
            ..lineTo(24.5 + side * 22, y + 4)
            ..close(),
          edge,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CarBodyPainter old) => false;
}

class _TyreBlock extends StatelessWidget {
  const _TyreBlock({required this.label, required this.temperature});

  final String label;
  final double temperature;

  @override
  Widget build(BuildContext context) {
    final available = temperature.isFinite && temperature > 0;
    final color = available ? gt7HeatColor(temperature) : gt7TextMuted;
    final reading = available ? '${temperature.toStringAsFixed(0)}°' : '—';

    return Semantics(
      label: '${context.tr(label)} $reading',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 17,
            height: 34,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFF222427),
              border: Border.all(color: gt7Text.withValues(alpha: .18)),
              borderRadius: BorderRadius.circular(1),
            ),
            child: ColoredBox(
              color: color.withValues(alpha: available ? 1 : .25),
            ),
          ),
          const SizedBox(height: 2),
          Text(reading, style: gt7Caption(size: 9, color: color)),
        ],
      ),
    );
  }
}

enum _Assist {
  abs,
  autoBrake,
  autoSteering,
  traction,
  stability,
  countersteering,
}

/// ABS and TCS can light on measured intervention. The other pictograms
/// remain neutral because no corresponding live state is available.
class _AssistRow extends StatelessWidget {
  const _AssistRow({required this.telemetry, required this.rpm});

  final TelemetryData telemetry;
  final bool rpm;

  @override
  Widget build(BuildContext context) {
    final aids = rpm
        ? const [_Assist.traction, _Assist.stability, _Assist.countersteering]
        : const [_Assist.abs, _Assist.autoBrake, _Assist.autoSteering];
    return Row(
      key: ValueKey(rpm ? 'hud-rpm-assists' : 'hud-speed-assists'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final aid in aids)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _AssistLamp(
              aid: aid,
              active: switch (aid) {
                _Assist.abs => (telemetry.absCut ?? 0) > 0,
                _Assist.traction => (telemetry.tcsCut ?? 0) > 0,
                _ => false,
              },
            ),
          ),
      ],
    );
  }
}

class _AssistLamp extends StatelessWidget {
  const _AssistLamp({required this.aid, required this.active});

  final _Assist aid;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: switch (aid) {
        _Assist.abs => 'ABS',
        _Assist.traction => 'TCS',
        _Assist.stability => 'ASM',
        _Assist.autoBrake => context.l10n.hudAutoDriveBrakes,
        _Assist.autoSteering => context.l10n.hudAutoDriveSteering,
        _Assist.countersteering => context.l10n.hudCountersteeringAssist,
      },
      child: CustomPaint(
        size: const Size.square(21),
        painter: _AssistPainter(aid: aid, active: active),
      ),
    );
  }
}

class _AssistPainter extends CustomPainter {
  const _AssistPainter({required this.aid, required this.active});

  final _Assist aid;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(10.5, 10.5);
    const black = Color(0xFF131416);
    final disk = active ? gt7Warn : gt7TextMuted.withValues(alpha: .76);
    canvas.drawCircle(center, 10, Paint()..color = disk);
    final line = Paint()
      ..color = black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final solid = Paint()..color = black;

    switch (aid) {
      case _Assist.abs:
      case _Assist.autoBrake:
        canvas.drawCircle(center, 5.8, line);
        final ring = Rect.fromCircle(center: center, radius: 7.8);
        canvas.drawArc(ring, -0.9, 1.8, false, line);
        canvas.drawArc(ring, math.pi - .9, 1.8, false, line);
        if (aid == _Assist.abs) {
          final text = TextPainter(
            text: const TextSpan(
              text: 'ABS',
              style: TextStyle(
                color: black,
                fontSize: 4.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
          text.dispose();
        } else {
          canvas.drawLine(const Offset(7, 10.5), const Offset(14, 10.5), line);
          canvas.drawCircle(const Offset(7.8, 10.5), 1.2, solid);
          canvas.drawCircle(const Offset(13.2, 10.5), 1.2, solid);
        }
      case _Assist.traction:
        canvas.drawPath(
          Path()
            ..moveTo(4, 10)
            ..lineTo(6, 6.5)
            ..lineTo(7.8, 4.5)
            ..lineTo(13.2, 4.5)
            ..lineTo(15, 6.5)
            ..lineTo(17, 10)
            ..lineTo(17, 11.5)
            ..lineTo(4, 11.5)
            ..close()
            ..moveTo(6, 7)
            ..lineTo(15, 7)
            ..moveTo(5.5, 11.5)
            ..lineTo(5.5, 13)
            ..moveTo(15.5, 11.5)
            ..lineTo(15.5, 13)
            ..moveTo(8, 13.5)
            ..lineTo(6, 15.5)
            ..lineTo(8, 17)
            ..moveTo(13, 13.5)
            ..lineTo(11, 15.5)
            ..lineTo(13, 17),
          line,
        );
      case _Assist.stability:
        canvas.drawPath(
          Path()
            ..moveTo(10.5, 4)
            ..lineTo(17, 16)
            ..lineTo(4, 16)
            ..close()
            ..moveTo(10.5, 8)
            ..lineTo(10.5, 12),
          line,
        );
        canvas.drawCircle(const Offset(10.5, 14), .7, solid);
      case _Assist.autoSteering:
        canvas.drawCircle(center, 6.6, line);
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 8.5)
            ..lineTo(10.5, 11.5)
            ..lineTo(16.5, 8.5)
            ..moveTo(10.5, 11.5)
            ..lineTo(10.5, 17),
          line,
        );
        canvas.drawCircle(center, 2.1, solid);
      case _Assist.countersteering:
        canvas.drawCircle(center, 5.7, line);
        canvas.drawCircle(center, 1.8, solid);
        canvas.drawLine(const Offset(7, 10.5), const Offset(14, 10.5), line);
        for (final (start, end) in const [
          (Offset(10.5, 2), Offset(10.5, 3.5)),
          (Offset(10.5, 17.5), Offset(10.5, 19)),
          (Offset(2, 10.5), Offset(3.5, 10.5)),
          (Offset(17.5, 10.5), Offset(19, 10.5)),
        ]) {
          canvas.drawLine(start, end, line);
        }
    }
  }

  @override
  bool shouldRepaint(_AssistPainter old) =>
      old.aid != aid || old.active != active;
}

/// Supplemental telemetry, alongside the tachometer or below the instruments.
class _EngineReadouts extends StatelessWidget {
  const _EngineReadouts({required this.telemetry, this.twoColumns = false});

  final TelemetryData telemetry;
  final bool twoColumns;

  static const _rowWidth = 86.0;
  static const _columnGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final entries = [
      (
        icon: Icons.oil_barrel_outlined,
        label: 'OIL',
        value: '${telemetry.oilTemp.toStringAsFixed(0)}°C',
      ),
      (
        icon: Icons.device_thermostat_outlined,
        label: 'WATER',
        value: '${telemetry.waterTemp.toStringAsFixed(0)}°C',
      ),
      (
        icon: Icons.speed_outlined,
        label: 'OIL PRESS',
        value: telemetry.oilPressure > 0
            ? telemetry.oilPressure.toStringAsFixed(1)
            : '—',
      ),
      (
        icon: Icons.album_outlined,
        label: 'BRAKE',
        value: '${telemetry.brake.toStringAsFixed(0)}%',
      ),
    ];

    return SizedBox(
      key: const ValueKey('hud-engine-readouts'),
      width: twoColumns ? _rowWidth * 2 + _columnGap : _rowWidth,
      child: Wrap(
        spacing: _columnGap,
        runSpacing: 3,
        children: [
          for (final entry in entries)
            Tooltip(
              message: context.tr(entry.label),
              child: SizedBox(
                width: _rowWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(entry.icon, size: 18, color: gt7TextMuted),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            context.tr(entry.value),
                            style: gt7Digital(size: 15, letterSpacing: .5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tyre heat colour, the game's cold-blue / optimal-white / warm-yellow /
/// hot-red progression.
Color gt7HeatColor(double temperature) {
  if (temperature < 60) return gt7Gain;
  if (temperature < 100) return gt7Text;
  if (temperature < 120) return gt7SlotB;
  return gt7Warn;
}

// ---------------------------------------------------------------------------
// MFD: the panel the game keeps under the cluster, cycled with left/right
// ---------------------------------------------------------------------------

class _MfdPanel extends StatelessWidget {
  const _MfdPanel({
    required this.telemetry,
    required this.page,
    this.trace,
    this.onPage,
  });

  final TelemetryData telemetry;
  final TrackTrace? trace;
  final int page;
  final ValueChanged<int>? onPage;

  @override
  Widget build(BuildContext context) {
    final index = page % mfdTitles.length;

    return SizedBox(
      width: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 350,
            child: Row(
              children: [
                _MfdArrow(
                  key: const ValueKey('mfd-previous'),
                  previous: true,
                  onTap: onPage == null
                      ? null
                      : () => onPage!((index - 1) % mfdTitles.length),
                ),
                Expanded(
                  child: Text(
                    context.tr(mfdTitles[index]),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: gt7Digital(size: 17, weight: FontWeight.w500),
                  ),
                ),
                _MfdArrow(
                  key: const ValueKey('mfd-next'),
                  onTap: onPage == null
                      ? null
                      : () => onPage!((index + 1) % mfdTitles.length),
                ),
              ],
            ),
          ),
          Container(
            height: 180 * MediaQuery.textScalerOf(context).scale(1),
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: _body(context, index),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < mfdTitles.length; i++)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == index ? gt7Text : const Color(0xFF3A3C40),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, int index) => switch (index) {
    0 => _sessionBest(context),
    1 => const ThrottleBrakeGraph(height: 130, bare: true),
    2 => _tyres(context),
    3 => _temps(context),
    4 => _gears(context),
    5 => const _SpeedRpmPage(),
    6 => _StintPage(trace: trace, telemetry: telemetry),
    7 => _TrackMapPage(trace: trace),
    8 => MotionPanel(telemetry: telemetry, trace: trace, bare: true),
    _ => _ElevationPage(trace: trace),
  };

  Widget _sessionBest(BuildContext context) {
    final best = gt7LapTime(telemetry.bestLapTime);
    final last = gt7LapTime(telemetry.lastLapTime);
    const missing = '--:--.---';
    final hasLast = last != missing;
    final bestKnown = best != missing;
    final gap = hasLast && bestKnown
        ? telemetry.lastLapTime - telemetry.bestLapTime
        : null;
    final lap = telemetry.currentLap;
    final numbered =
        (telemetry.recentCompletedLaps.isNotEmpty
                ? telemetry.recentCompletedLaps
                : [
                    if (hasLast && lap > 1 && lap < 0xFFFF)
                      (number: lap - 1, durationMs: telemetry.lastLapTime),
                    ...?trace
                        ?.recentCompletedLaps(lap)
                        .where(
                          (record) => !hasLast || record.number != lap - 1,
                        ),
                  ])
            .take(3);

    return Center(
      child: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final record in numbered) ...[
              _mfdRow(
                context,
                '${record.number}',
                gt7LapTime(record.durationMs),
                gap: bestKnown
                    ? record.durationMs - telemetry.bestLapTime
                    : null,
                showGap: true,
              ),
              const SizedBox(height: 2),
            ],
            _mfdRow(context, 'LAST', last, gap: gap, showGap: true),
            const SizedBox(height: 2),
            _mfdRow(context, 'BEST', best, best: bestKnown),
            const SizedBox(height: 2),
            Tooltip(
              message: context.tr(
                'THEORETICAL BEST NEEDS SECTOR TIMES, WHICH GT7 DOES NOT SEND',
              ),
              child: _mfdRow(context, 'OPT.', missing, unavailable: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mfdRow(
    BuildContext context,
    String label,
    String time, {
    int? gap,
    bool showGap = false,
    bool best = false,
    bool unavailable = false,
  }) {
    const neutral = Color(0xFFC5C6C8);
    const dark = Color(0xFF232427);
    final timeText = time == '--:--.---'
        ? "––'––.–––"
        : time.replaceFirst(':', "'");
    final gapColor = switch (gap) {
      final int value when value > 0 => const Color(0xFF852D24),
      final int value when value < 0 => const Color(0xFF205789),
      _ => dark,
    };
    final gapText = gap == null ? '—' : (gap / 1000).abs().toStringAsFixed(3);
    final sign = gap != null && gap < 0 ? '−' : '+';

    Widget cell(String value, Color fill, Color ink, {double size = 15}) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: SizedBox(
            height: MediaQuery.textScalerOf(context).scale(size),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: gt7Digital(
                  size: size,
                  color: ink,
                  weight: FontWeight.w500,
                  letterSpacing: .6,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: cell(
            context.tr(label),
            best ? const Color(0xFF74B54E) : (unavailable ? dark : neutral),
            unavailable ? gt7TextMuted : Colors.black,
            size: 12,
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          flex: 4,
          child: cell(
            context.tr(timeText),
            dark,
            best
                ? const Color(0xFF83DB62)
                : (unavailable ? gt7TextMuted : gt7Text),
            size: 12,
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          flex: 3,
          child: showGap
              ? cell(
                  gap == null ? gapText : '$sign ${context.tr(gapText)}',
                  gapColor,
                  gt7Text,
                  size: 12,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _tyres(BuildContext context) {
    final tyres = <(String, double)>[
      ('FL', telemetry.tireTempFL),
      ('FR', telemetry.tireTempFR),
      ('RL', telemetry.tireTempRL),
      ('RR', telemetry.tireTempRR),
    ];

    return Row(
      children: [
        for (final (label, temperature) in tyres) ...[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.tr(label), style: gt7Caption(size: 10)),
                const SizedBox(height: 6),
                Text(
                  context.tr(temperature.toStringAsFixed(0)),
                  style: gt7Digital(size: 22, color: gt7HeatColor(temperature)),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('°C'),
                  style: gt7Caption(
                    color: gt7TextMuted.withValues(alpha: 0.7),
                    size: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(1),
                    child: Stack(
                      children: [
                        Container(
                          height: 4,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        FractionallySizedBox(
                          widthFactor: ((temperature - 20) / 130).clamp(
                            0.05,
                            1.0,
                          ),
                          child: Container(
                            height: 4,
                            color: gt7HeatColor(temperature),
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
      ],
    );
  }

  Widget _temps(BuildContext context) {
    final rows = <(String, String)>[
      ('OIL', '${telemetry.oilTemp.toStringAsFixed(1)} °C'),
      ('WATER', '${telemetry.waterTemp.toStringAsFixed(1)} °C'),
      ('OIL PRESS', telemetry.oilPressure.toStringAsFixed(2)),
      ('RIDE HEIGHT', '${telemetry.rideHeight.toStringAsFixed(0)} mm'),
      ('BOOST', telemetry.boost.toStringAsFixed(2)),
      ('BRAKE', '${telemetry.brake.toStringAsFixed(0)} %'),
    ];

    return Wrap(
      spacing: 26,
      runSpacing: 12,
      children: [
        for (final (label, value) in rows)
          SizedBox(
            width: 132,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    context.tr(label),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: gt7Caption(size: 9),
                  ),
                ),
                const SizedBox(width: 6),
                Text(context.tr(value), style: gt7Digital(size: 14)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _gears(BuildContext context) {
    final ratios = <double>[
      telemetry.gear1,
      telemetry.gear2,
      telemetry.gear3,
      telemetry.gear4,
      telemetry.gear5,
      telemetry.gear6,
      telemetry.gear7,
      telemetry.gear8,
    ];
    final usable = ratios.where((r) => r > 0).toList();

    if (usable.isEmpty) {
      return Center(
        child: Text(
          context.tr('GEAR RATIOS NOT IN THIS PACKET'),
          style: gt7Caption(
            color: gt7TextMuted.withValues(alpha: 0.7),
            size: 10,
          ),
        ),
      );
    }

    final maxRatio = usable.reduce(math.max);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < usable.length; i++) ...[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  context.tr(usable[i].toStringAsFixed(2)),
                  style: gt7Digital(size: 10, color: gt7TextMuted),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 78 * (usable[i] / maxRatio),
                  decoration: BoxDecoration(
                    color: i + 1 == telemetry.currentGear
                        ? gt7SlotB
                        : gt7Text.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(height: 5),
                Text(context.tr('${i + 1}'), style: gt7Caption(size: 9)),
              ],
            ),
          ),
          const SizedBox(width: 5),
        ],
      ],
    );
  }
}

class _MfdArrow extends StatelessWidget {
  const _MfdArrow({super.key, this.previous = false, this.onTap});

  final bool previous;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.tr(previous ? 'Previous' : 'Next'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Color(0xFF292A2D),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 22,
                  child: Icon(
                    previous ? Icons.arrow_left : Icons.arrow_right,
                    size: 20,
                    color: gt7Text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MFD pages that need their own history: the speed/rev cloud and the stint
// ---------------------------------------------------------------------------

/// The game's Data Logger draws speed against revs as a cloud - the shape is
/// the gear-ratio ladder of the car. Same idea here, coloured by gear.
class _SpeedRpmPage extends StatefulWidget {
  const _SpeedRpmPage();

  @override
  State<_SpeedRpmPage> createState() => _SpeedRpmPageState();
}

class _SpeedRpmPageState extends State<_SpeedRpmPage> {
  static const int _maxPoints = 900;

  final List<(double, double, int)> _points = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(milliseconds: 120),
      (_) => _sample(),
    );
  }

  void _sample() {
    final telemetry = context.read<TelemetryService>().telemetry;
    if (telemetry == null || !mounted) return;

    setState(() {
      _points.add((
        telemetry.speed.clamp(0, 600).toDouble(),
        telemetry.rpm.clamp(0, 12000).toDouble(),
        telemetry.currentGear,
      ));
      if (_points.length > _maxPoints) _points.removeAt(0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Each gear gets its own colour, so the ladder reads as gears rather than
  /// as one blob.
  static const List<Color> _gearColors = [
    gt7SlotA,
    gt7SlotB,
    gt7Best,
    gt7Gain,
    Color(0xFF5FD08A),
    Color(0xFFE08A5F),
    gt7Warn,
    Color(0xFFB0B7C3),
  ];

  @override
  Widget build(BuildContext context) {
    if (_points.isEmpty) {
      return Center(
        child: Text(
          context.tr('COLLECTING…'),
          style: gt7Caption(
            color: gt7TextMuted.withValues(alpha: 0.7),
            size: 10,
          ),
        ),
      );
    }

    final maxSpeed = _points
        .map((p) => p.$1)
        .reduce(math.max)
        .clamp(120.0, 600.0);
    final maxRpm = _points
        .map((p) => p.$2)
        .reduce(math.max)
        .clamp(4000.0, 12000.0);

    return Row(
      // stretch, otherwise the childless CustomPaint gets zero height
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomPaint(
            // explicit size: a childless CustomPaint otherwise collapses to
            // zero when its constraints are loose
            size: const Size(double.infinity, double.infinity),
            painter: _SpeedRpmPainter(
              l10n: context.l10n,
              points: _points,
              maxSpeed: maxSpeed,
              maxRpm: maxRpm,
              colors: _gearColors,
              grid: Colors.white.withValues(alpha: 0.10),
              label: gt7TextMuted,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(context.tr('SPEED →'), style: gt7Caption(size: 7)),
            const SizedBox(height: 4),
            Text(
              context.tr('${maxSpeed.toStringAsFixed(0)} km/h'),
              style: gt7Digital(size: 12),
            ),
            const SizedBox(height: 10),
            Text(context.tr('RPM ↑'), style: gt7Caption(size: 7)),
            const SizedBox(height: 4),
            Text(
              context.tr(maxRpm.toStringAsFixed(0)),
              style: gt7Digital(size: 12),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpeedRpmPainter extends CustomPainter {
  _SpeedRpmPainter({
    required this.l10n,
    required this.points,
    required this.maxSpeed,
    required this.maxRpm,
    required this.colors,
    required this.grid,
    required this.label,
  });
  final AppLocalizations l10n;

  final List<(double, double, int)> points;
  final double maxSpeed;
  final double maxRpm;
  final List<Color> colors;
  final Color grid;
  final Color label;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 44.0;
    final rect = Rect.fromLTRB(left, 6, size.width - 4, size.height - 16);
    if (rect.width <= 8 || rect.height <= 8) return;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = rect.bottom - rect.height * (i / 4);
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);
      _text(
        canvas,
        (maxRpm * i / 4).toStringAsFixed(0),
        Offset(rect.left - 6, y),
        right: true,
      );
    }
    for (var i = 0; i <= 4; i++) {
      final x = rect.left + rect.width * (i / 4);
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), gridPaint);
      _text(
        canvas,
        (maxSpeed * i / 4).toStringAsFixed(0),
        Offset(x, rect.bottom + 3),
        center: true,
      );
    }

    canvas.save();
    canvas.clipRect(rect);
    final paint = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final (speed, rpm, gear) in points) {
      paint.color = colors[gear.abs() % colors.length].withValues(alpha: 0.55);
      final x = rect.left + rect.width * (speed / maxSpeed).clamp(0.0, 1.0);
      final y = rect.bottom - rect.height * (rpm / maxRpm).clamp(0.0, 1.0);
      canvas.drawCircle(Offset(x, y), 1.2, paint);
    }
    canvas.restore();
  }

  void _text(
    Canvas canvas,
    String value,
    Offset anchor, {
    bool right = false,
    bool center = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: l10n.uiText(value),
        style: TextStyle(
          color: label,
          fontSize: 8,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = switch ((right, center)) {
      (true, _) => Offset(
        anchor.dx - painter.width,
        anchor.dy - painter.height / 2,
      ),
      (_, true) => Offset(anchor.dx - painter.width / 2, anchor.dy),
      _ => anchor,
    };
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_SpeedRpmPainter old) =>
      l10n.localeName != old.l10n.localeName ||
      old.points.length != points.length;
}

/// Fuel per lap and how far the tank still goes - the game shows this on its
/// fuel-map page; here it is measured from the car's own consumption.
class _StintPage extends StatelessWidget {
  const _StintPage({this.trace, this.telemetry});

  final TrackTrace? trace;
  final TelemetryData? telemetry;

  @override
  Widget build(BuildContext context) {
    final telemetry = this.telemetry;
    if (telemetry == null) {
      return Center(
        child: Text(context.tr('NO DATA'), style: gt7Caption(size: 10)),
      );
    }

    // Fuel per lap is arithmetic on a real packet field, so it is the one
    // "strategy" number we can honestly show. The lap bookkeeping lives in the
    // trace, which every view shares.
    final perLap = trace?.fuelPerLap;
    final lapsLeft = trace?.lapsRemaining;
    final ratio = telemetry.maxFuel > 0
        ? (telemetry.fuel / telemetry.maxFuel).clamp(0.0, 1.0)
        : 0.0;

    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _stintRow(
                context,
                'FUEL',
                telemetry.isEV
                    ? 'ELECTRIC'
                    : '${telemetry.fuel.toStringAsFixed(1)} / '
                          '${telemetry.maxFuel.toStringAsFixed(0)} L',
              ),
              const SizedBox(height: 8),
              _stintRow(
                context,
                'PER LAP',
                perLap == null ? '—' : '${perLap.toStringAsFixed(2)} L',
              ),
              const SizedBox(height: 8),
              _stintRow(
                context,
                'REMAINING',
                lapsLeft == null ? '—' : '${lapsLeft.floor()} LAPS',
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        SizedBox(
          width: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(context.tr('TANK'), style: gt7Caption(size: 9)),
              const SizedBox(height: 6),
              Text(
                context.tr('${(ratio * 100).round()}%'),
                style: gt7Digital(
                  size: 20,
                  color: ratio <= 0.2 ? gt7Warn : gt7Text,
                ),
              ),
              const SizedBox(height: 6),
              if (trace?.lastLapFuel != null)
                Text(
                  context.tr(
                    'LAST ${trace!.lastLapFuel!.toStringAsFixed(2)} L',
                  ),
                  style: gt7Caption(color: gt7TextMuted, size: 8),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stintRow(BuildContext context, String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(
            context.tr(label),
            style: gt7Caption(color: gt7TextMuted, size: 9),
          ),
        ),
        Flexible(child: Text(context.tr(value), style: gt7Digital(size: 15))),
      ],
    );
  }
}

/// The MFD page that draws where the car has been: the route comes straight out
/// of the packet's coordinates, so it is the navigation view of the session.
class _TrackMapPage extends StatelessWidget {
  const _TrackMapPage({this.trace});

  final TrackTrace? trace;

  @override
  Widget build(BuildContext context) {
    final trace = this.trace;

    if (trace == null || !trace.hasRoute) {
      return Center(
        child: Text(
          context.tr(
            'NO ROUTE YET — GT7 SENDS THE CAR\'S POSITION IN EVERY PACKET, '
            'SO THE MAP APPEARS AS SOON AS YOU MOVE',
          ),
          textAlign: TextAlign.center,
          style: gt7Caption(
            color: gt7TextMuted.withValues(alpha: 0.6),
            size: 8,
          ),
        ),
      );
    }

    return HudCourseMap(
      trace: trace,
      course: context.watch<TrackTraceRepository?>()?.course,
    );
  }
}

/// The MFD page that shows the shape of the lap in profile.
class _ElevationPage extends StatelessWidget {
  const _ElevationPage({this.trace});

  final TrackTrace? trace;

  @override
  Widget build(BuildContext context) {
    final trace = this.trace;
    if (trace == null || !trace.hasRoute) {
      return Center(
        child: Text(
          context.tr(
            'THE PROFILE COMES FROM THE CAR\'S HEIGHT IN EVERY PACKET — '
            'IT APPEARS AS SOON AS YOU MOVE',
          ),
          textAlign: TextAlign.center,
          style: gt7Caption(
            color: gt7TextMuted.withValues(alpha: 0.6),
            size: 8,
          ),
        ),
      );
    }

    return ElevationProfile(
      trace: trace,
      height: 120,
      label: 'ELEVATION',
      panel: false,
    );
  }
}
