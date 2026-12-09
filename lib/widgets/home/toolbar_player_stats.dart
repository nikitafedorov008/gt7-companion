import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Official workout target, in kilometres. Completion never exceeds one turn.
double workoutProgress(double kilometres) =>
    (kilometres / 42.195).clamp(0.0, 1.0);

class ToolbarPlayerStats extends StatelessWidget {
  const ToolbarPlayerStats({
    super.key,
    required this.level,
    required this.experience,
    required this.kilometres,
    this.compact = false,
  });
  final int? level, experience;
  final double? kilometres;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final collector = ru ? 'Уровень коллекции' : 'Collector Level';
    final workout = ru ? 'Ежедневный марафон' : 'Daily Workout';
    final locale = Localizations.localeOf(context).toString();
    final points = experience == null
        ? '—'
        : NumberFormat.decimalPattern(locale).format(experience! ~/ 1000);
    final distance = kilometres == null
        ? '—'
        : NumberFormat('0.0', locale).format(kilometres);
    final km = ru ? 'км' : 'km';
    final foreground = theme.colorScheme.onSurface;
    final pink = Color.lerp(theme.colorScheme.error, Colors.pinkAccent, .8)!;
    final orange = Color.lerp(
      theme.colorScheme.secondary,
      Colors.deepOrange,
      .85,
    )!;
    Widget label(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelSmall?.copyWith(
        fontSize: 10,
        color: foreground.withValues(alpha: .7),
      ),
    );
    return Semantics(
      label:
          '$collector: ${level ?? '—'}. $workout: $distance $km / 42.195 $km',
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message:
                  '$collector: ${level ?? '—'}${experience == null ? '' : '\n$points ${ru ? 'очк.' : 'pts'}'}',
              child: Row(
                children: [
                  if (!compact)
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          label(collector),
                          Text(
                            experience == null
                                ? '—'
                                : '$points ${ru ? 'очк.' : 'pts'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  Container(
                    key: const ValueKey('toolbar-collector'),
                    width: compact ? 30 : 34,
                    height: compact ? 30 : 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: pink, width: 2.5),
                    ),
                    child: Text(
                      '${level ?? '—'}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: compact ? 14 : 17,
                        color: pink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          VerticalDivider(
            width: compact ? 6 : 16,
            indent: 6,
            endIndent: 6,
            color: foreground.withValues(alpha: .25),
          ),
          Expanded(
            child: Tooltip(
              message: '$workout: $distance / 42.195 $km',
              child: Row(
                children: [
                  if (!compact)
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          label(workout),
                          Text(
                            '$distance $km',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  WorkoutRunner(
                    progress: kilometres == null
                        ? null
                        : workoutProgress(kilometres!),
                    color: orange,
                    size: compact ? 30 : 34,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Only this small repaint boundary ticks; profile data and labels stay still.
// Official static runner artwork: gran-turismo.com/common/dist/gt7/companion/
// images/1778dc4bd6a9df6be67620d19b79f77c.png. Motion is native Flutter.
class WorkoutRunner extends StatefulWidget {
  const WorkoutRunner({
    super.key,
    required this.progress,
    required this.color,
    this.size = 34,
  });
  final double? progress;
  final Color color;
  final double size;
  @override
  State<WorkoutRunner> createState() => _WorkoutRunnerState();
}

class _WorkoutRunnerState extends State<WorkoutRunner>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  bool _resumed = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(covariant WorkoutRunner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _update();
  }

  void _update() {
    final animate =
        _resumed &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        widget.progress != null;
    if (animate && !_animation.isAnimating) _animation.repeat();
    if (!animate) _animation.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.square(
      dimension: widget.size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _WorkoutRing(widget.progress, widget.color)),
          AnimatedBuilder(
            animation: _animation,
            child: Image.asset(
              'assets/images/gt7_workout_runner.png',
              key: const ValueKey('toolbar-workout-runner'),
              color: widget.progress == null
                  ? widget.color.withValues(alpha: .35)
                  : widget.color,
              width: widget.size * .72,
              height: widget.size * .72,
            ),
            builder: (context, child) {
              final stride = math.sin(_animation.value * math.pi * 2);
              return Center(
                child: Transform.translate(
                  offset: Offset(
                    stride * widget.size * .018,
                    -stride.abs() * widget.size * .035,
                  ),
                  child: Transform.rotate(angle: stride * .025, child: child),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _WorkoutRing extends CustomPainter {
  const _WorkoutRing(this.progress, this.color);
  final double? progress;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero),
        radius = size.shortestSide / 2 - 1.5;
    final pen = Paint()
      ..color = color.withValues(alpha: .25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, pen);
    if (progress != null && progress! > 0) {
      pen.color = color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * progress!,
        false,
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WorkoutRing oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
