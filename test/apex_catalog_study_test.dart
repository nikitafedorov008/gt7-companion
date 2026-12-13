import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/apex/catalog/figure_registry.dart';
import 'package:gt7_companion/models/apex/catalog/figure_motion.dart';
import 'package:gt7_companion/models/apex/catalog/figure_study.dart';

void main() {
  test(
    'All 72 reviewed sources resolve to a staged explanation in both languages',
    () {
      final used = <String>{};
      var steps = 0;
      for (final figure in ApexCatalogFigure.values) {
        final study = figure.study;
        if (study == null) continue;
        expect(used.add(figure.imageId), isTrue);
        expect(study.length, greaterThanOrEqualTo(2));
        for (final step in study) {
          steps++;
          expect(step.ru, isNotEmpty);
          expect(step.en, isNotEmpty);
          expect(step.region.width, greaterThan(0));
          expect(step.region.height, greaterThan(0));
          expect(step.region.left, greaterThanOrEqualTo(0));
          expect(step.region.top, greaterThanOrEqualTo(0));
          expect(step.region.right, lessThanOrEqualTo(1));
          expect(step.region.bottom, lessThanOrEqualTo(1));
          final bounds = step.sweepBounds;
          if (bounds != null) {
            final (low, high) = bounds;
            expect(step.sweep, isNotNull);
            expect(low, inInclusiveRange(0, 1));
            expect(high, inInclusiveRange(low, 1));
          }
          if (step.path.isEmpty) continue;
          expect(step.sweep, isNull);
          expect(step.path.toSet().length, greaterThan(1));
          for (final point in step.path) {
            expect(point.dx, inInclusiveRange(0, 1));
            expect(point.dy, inInclusiveRange(0, 1));
          }
        }
      }
      expect(used, unorderedEquals(ApexFigureStudy.imageIds));
      expect(used, hasLength(72));
      expect(steps, 153);
    },
  );

  test('Steps advance in source order and complete the last stage at 100%', () {
    for (final count in [2, 3, 4]) {
      for (var step = 0; step < count; step++) {
        expect(ApexFigureStudy.sample(count, step / count), (step, 0.0));
        final (index, phase) = ApexFigureStudy.sample(
          count,
          (step + .5) / count,
        );
        expect(index, step);
        expect(phase, closeTo(.5, 1e-12));
      }
      expect(ApexFigureStudy.sample(count, 1), (count - 1, 1.0));
    }
  });

  test(
    'Mechanical artwork is mapped only to reviewed sources, with every renderer covered',
    () {
      final mechanical = ApexCatalogFigure.values
          .where((figure) => figure.motion != null)
          .toList();
      expect(mechanical, hasLength(35));
      expect(
        mechanical.map((entry) => entry.motion).toSet(),
        unorderedEquals(ApexFigureMotion.values),
      );
      expect(mechanical.every((entry) => entry.study != null), isTrue);
    },
  );
}
