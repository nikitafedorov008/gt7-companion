import 'package:flutter/material.dart';

import '../../models/telemetry/course_map.dart';
import '../../models/telemetry/track_trace.dart';
import '../../theme/gt7_theme.dart';
import 'track_map.dart';

class HudCourseMap extends StatelessWidget {
  const HudCourseMap({super.key, required this.trace, this.course});

  final TrackTrace trace;
  final CourseMap? course;

  @override
  Widget build(BuildContext context) {
    final course = this.course;
    if (course == null) {
      return TrackMap(
        key: const ValueKey('hud-recorded-route'),
        trace: trace,
        padding: 6,
        colorBySpeed: false,
        grid: false,
        showGhost: false,
        showStartFinish: false,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TrackMap(
            key: const ValueKey('hud-course-outline'),
            trace: trace,
            course: course,
            style: TrackMapStyle.hud,
            padding: 9,
            grid: false,
            colorBySpeed: false,
            showGhost: false,
            showStartFinish: false,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          course.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gt7Caption(color: gt7TextMuted, size: 9),
        ),
      ],
    );
  }
}
