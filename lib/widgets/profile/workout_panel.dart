import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:provider/provider.dart';
import '../../l10n/ui_messages.dart';
import '../../repositories/gt7_auth_repository.dart';
import '../../repositories/profile_dashboard_repository.dart';
import '../gt_loading_indicator.dart';
import '../home/toolbar_player_stats.dart';

class ProfilePanel extends StatelessWidget {
  const ProfilePanel({super.key, required this.child, this.padding = 16});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .12),
      ),
    ),
    child: child,
  );
}

class MarathonPanel extends StatelessWidget {
  const MarathonPanel({super.key});
  @override
  Widget build(BuildContext context) => Consumer<Gt7AuthRepositoryImpl>(
    builder: (context, auth, _) {
      final l = context.l10n, theme = Theme.of(context);
      final km = auth.workoutKmAt(DateTime.now());
      final orange = Color.lerp(
        theme.colorScheme.error,
        Colors.deepOrange,
        .8,
      )!;
      final number = km == null
          ? '—'
          : NumberFormat(
              '0.00',
              Localizations.localeOf(context).toString(),
            ).format(km);
      return ProfilePanel(
        key: const ValueKey('profile-marathon'),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.myPageMarathon, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Text(
                    '$number ${l.myPageKm}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    km != null && km >= 42.195
                        ? l.myPageCompleted
                        : l.myPageTarget,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: km != null && km >= 42.195 ? orange : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            WorkoutRunner(
              progress: km == null ? null : workoutProgress(km),
              color: orange,
              size: 60,
            ),
          ],
        ),
      );
    },
  );
}

class WorkoutPanel extends StatelessWidget {
  const WorkoutPanel({super.key});
  @override
  Widget build(BuildContext context) => Consumer<ProfileDashboardRepository>(
    builder: (context, repo, _) {
      final l = context.l10n, theme = Theme.of(context);
      final accent = Color.lerp(
        theme.colorScheme.onSurface,
        Colors.indigoAccent,
        .65,
      )!;
      final history = repo.history;
      final number = NumberFormat(
        '0.00',
        Localizations.localeOf(context).toString(),
      );
      final days = DateTime(repo.month.year, repo.month.month + 1, 0).day;
      final values = history == null
          ? <double>[]
          : [
              for (var i = 0; i < days; i++)
                i < history.drivingDistanceMeters.length && i < repo.elapsedDays
                    ? history.drivingDistanceMeters[i] / 1000
                    : 0.0,
            ];
      Widget total(String label, String value, {String? unit}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(color: accent),
          ),
          if (unit != null) Text(unit, style: theme.textTheme.labelSmall),
        ],
      );
      return ProfilePanel(
        key: const ValueKey('profile-workout'),
        child: Column(
          children: [
            Text(l.myPageWorkout, style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Divider(color: accent),
            Row(
              children: [
                IconButton(
                  key: const ValueKey('profile-month-previous'),
                  tooltip: l.myPagePrevious,
                  onPressed: () => repo.selectMonth(
                    DateTime(repo.month.year, repo.month.month - 1),
                  ),
                  icon: Icon(Icons.chevron_left, color: accent),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(
                      Localizations.localeOf(context).toString(),
                    ).format(repo.month),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: accent),
                  ),
                ),
                IconButton(
                  key: const ValueKey('profile-month-next'),
                  tooltip: l.myPageNext,
                  onPressed: repo.canGoNext
                      ? () => repo.selectMonth(
                          DateTime(repo.month.year, repo.month.month + 1),
                        )
                      : null,
                  icon: Icon(
                    Icons.chevron_right,
                    color: repo.canGoNext ? accent : null,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 190,
              child: history == null
                  ? Center(
                      child: repo.isLoading
                          ? const GtLoadingIndicator()
                          : Text(l.myPageUnavailable),
                    )
                  : Semantics(
                      label:
                          '${l.myPageWorkout}, ${number.format(repo.totalKm)} ${l.myPageKm}',
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _DistanceBars(
                            values,
                            theme.colorScheme.onSurface,
                            accent,
                          ),
                        ),
                      ),
                    ),
            ),
            if (repo.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l.myPageHistoryError,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (repo.error != null || (history == null && !repo.isLoading))
              TextButton(
                key: const ValueKey('profile-month-retry'),
                onPressed: () => repo.load(force: true),
                child: Text(l.myPageRetry),
              ),
            if (repo.isLoading && history != null)
              const Padding(
                padding: EdgeInsets.all(4),
                child: GtLoadingIndicator(size: 18),
              ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, bounds) {
                final cells = [
                  total(
                    l.myPageTotal,
                    history == null ? '—' : number.format(repo.totalKm),
                    unit: l.myPageKm,
                  ),
                  total(
                    l.myPageAverage,
                    repo.averageKm == null
                        ? '—'
                        : number.format(repo.averageKm),
                    unit: l.myPageKm,
                  ),
                  total(
                    l.myPageCompletions,
                    repo.completedMarathons?.toString() ?? '—',
                  ),
                ];
                if (bounds.maxWidth < 350 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                  return Wrap(spacing: 24, runSpacing: 16, children: cells);
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final cell in cells)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: cell,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class _DistanceBars extends CustomPainter {
  const _DistanceBars(this.values, this.foreground, this.accent);
  final List<double> values;
  final Color foreground, accent;
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maximum = math.max(
      50.0,
      (values.reduce(math.max) / 25).ceil() * 25.0,
    );
    final chart = Rect.fromLTWH(
      0,
      12,
      math.max(0, size.width - 30),
      size.height - 36,
    );
    final step = chart.width / values.length;
    final pen = Paint()..color = foreground.withValues(alpha: .07);
    for (var i = 0; i < values.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          chart.left + i * step + step * .3,
          chart.top,
          step * .4,
          chart.height,
        ),
        pen,
      );
    }
    pen.color = foreground.withValues(alpha: .7);
    for (var i = 0; i < values.length; i++) {
      final h = (values[i] / maximum).clamp(0, 1) * chart.height;
      canvas.drawRect(
        Rect.fromLTWH(
          chart.left + i * step + step * .3,
          chart.bottom - h,
          step * .4,
          h,
        ),
        pen,
      );
    }
    for (final value in [0.0, maximum / 2, maximum]) {
      final y = chart.bottom - value / maximum * chart.height;
      canvas.drawLine(
        Offset(0, y),
        Offset(chart.right, y),
        Paint()..color = foreground.withValues(alpha: .12),
      );
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: value.toInt().toString(),
          style: TextStyle(
            color: foreground.withValues(alpha: .6),
            fontSize: 10,
          ),
        ),
      )..layout();
      text.paint(canvas, Offset(chart.right + 5, y - 6));
    }
    final label = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '1',
        style: TextStyle(color: foreground.withValues(alpha: .6), fontSize: 10),
      ),
    )..layout();
    label.paint(canvas, Offset(0, chart.bottom + 5));
    final last = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '${values.length}',
        style: TextStyle(color: foreground.withValues(alpha: .6), fontSize: 10),
      ),
    )..layout();
    last.paint(canvas, Offset(chart.right - last.width, chart.bottom + 5));
  }

  @override
  bool shouldRepaint(covariant _DistanceBars old) =>
      !listEquals(values, old.values) ||
      foreground != old.foreground ||
      accent != old.accent;
}
