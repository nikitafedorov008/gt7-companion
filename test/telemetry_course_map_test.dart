import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/telemetry/course_map.dart';
import 'package:gt7_companion/models/telemetry/telemetry_data.dart';
import 'package:gt7_companion/repositories/track_repository.dart';
import 'package:gt7_companion/services/telemetry_service.dart';
import 'package:gt7_companion/widgets/telemetry/hud_course_map.dart';
import 'package:gt7_companion/widgets/telemetry/track_map.dart';

class _TelemetryFeed extends TelemetryService {
  @override
  TelemetryData? telemetry;

  void send(Offset point) {
    telemetry = TelemetryData()
      ..posX = point.dx
      ..posZ = point.dy
      ..currentLap = 1;
    notifyListeners();
  }
}

void main() {
  test('Rounds the sampled outline while leaving capture gaps open', () {
    final course = CourseMap(
      id: 'capture',
      name: 'Capture',
      points: const [
        Offset(0, 0),
        Offset(20, 0),
        Offset(20, 20),
        Offset(200, 200),
        Offset(220, 200),
      ],
    );
    final sections = course.outline.computeMetrics().toList();
    expect(sections, hasLength(2));
    expect(sections.first.isClosed, isFalse);
    expect(sections.first.length, greaterThan(40));
    expect(sections.first.length, lessThan(43));
    expect(sections.last.length, closeTo(20, .01));
    final corner = sections.first.getTangentForOffset(
      sections.first.length / 2,
    )!;
    expect(corner.position.dx, closeTo(20, .1));
    expect(corner.position.dy, closeTo(0, .1));
    expect(corner.vector.dx, closeTo(corner.vector.dy, .05));
  });

  test(
    'Identifies an imported course from a short section in world coordinates',
    () {
      final catalog = CourseMapCatalog.fromJson(
        File('assets/tracks/course_maps.json').readAsStringSync(),
      );
      final course = catalog.courses['f18da2']!;
      expect(course.name, 'Tsukuba Circuit');
      expect(course.hasContinuousLoop, isTrue);
      expect(catalog.identify(course.points.take(6).toList()), isNull);
      expect(catalog.identify(course.points.take(18).toList()), same(course));
      expect(
        catalog.identify(
          course.points.take(18).map((p) => p.translate(9000, 9000)).toList(),
        ),
        isNull,
      );
    },
  );

  test('Waits for a fork and distinguishes opposite directions', () {
    final common = [for (var x = 1.0; x <= 100; x += 10) Offset(x, 10)];
    final north = [
      ...common,
      for (var z = 20.0; z <= 190; z += 10) Offset(common.last.dx, z),
    ];
    final south = [
      ...common,
      for (var z = 0.0; z >= -170; z -= 10) Offset(common.last.dx, z),
    ];
    final catalog = CourseMapCatalog([
      CourseMap(id: 'north', name: 'North', points: north),
      CourseMap(id: 'south', name: 'South', points: south),
      CourseMap(
        id: 'reverse',
        name: 'North reverse',
        points: north.reversed.toList(),
      ),
    ]);
    expect(catalog.identify(common), isNull);
    expect(catalog.identify(north.sublist(4, 21))?.id, 'north');
    expect(
      catalog.identify(north.sublist(4, 21).reversed.toList())?.id,
      'reverse',
    );
  });

  testWidgets(
    'HUD shows live trace until the repository recognizes the course',
    (tester) async {
      final catalog = (await tester.runAsync(CourseMapCatalog.load))!;
      final tsukuba = catalog.courses['f18da2']!;
      final service = _TelemetryFeed();
      final repository = TrackTraceRepository(service);
      addTearDown(() {
        repository.dispose();
        service.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                height: 110,
                child: ListenableBuilder(
                  listenable: repository,
                  builder: (context, child) => repository.hasRoute
                      ? HudCourseMap(
                          trace: repository.trace,
                          course: repository.course,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final point in tsukuba.points.take(5)) {
          service.send(point);
        }
        await CourseMapCatalog.load();
      });
      await tester.pump();
      expect(find.byKey(const ValueKey('hud-recorded-route')), findsOneWidget);
      expect(find.text(tsukuba.name), findsNothing);

      for (final point in tsukuba.points.skip(5).take(13)) {
        service.send(point);
      }
      await tester.pump();
      final map = tester.widget<TrackMap>(
        find.byKey(const ValueKey('hud-course-outline')),
      );
      expect(map.course, same(tsukuba));
      expect(map.headingUp, isFalse);
      expect(map.tilt, 0);
      expect(find.text(tsukuba.name), findsOneWidget);

      service.send(const Offset(9000, 9000));
      await tester.pump();
      expect(repository.course, isNull);
      expect(find.text(tsukuba.name), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
