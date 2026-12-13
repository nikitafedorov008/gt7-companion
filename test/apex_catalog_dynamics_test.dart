import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/apex/catalog/figure_registry.dart';

void main() {
  test('Source anchors fit the image and provide a nonzero path', () {
    for (final figure in ApexCatalogFigure.values) {
      expect(figure.aspectRatio, greaterThan(0), reason: figure.imageId);
      expect(figure.russianTitle, isNotEmpty);
      expect(figure.englishTitle, isNotEmpty);
      expect(figure.guides, isNotEmpty);
      for (final guide in figure.guides) {
        expect(guide.points.toSet().length, greaterThan(1));
        for (final point in guide.points) {
          expect(point.dx, inInclusiveRange(0, 1));
          expect(point.dy, inInclusiveRange(0, 1));
        }
      }
    }
  });

  test('Reciprocating and opposed guides have the intended phase', () {
    const points = [Offset(.2, .3), Offset(.4, .8)];
    const stroke = ApexGuide(points, oscillates: true);
    const opposed = ApexGuide(points, oscillates: true, reverse: true);
    expect(stroke.position(0), 0);
    expect(stroke.position(.25), closeTo(.5, 1e-9));
    expect(stroke.position(.5), 1);
    expect(stroke.position(1), 0);
    expect(opposed.position(0), 1);
    expect(opposed.position(.5), 0);
    expect(const ApexGuide(points).position(.75), .75);
  });
}
