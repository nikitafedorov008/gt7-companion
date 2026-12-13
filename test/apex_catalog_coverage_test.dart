import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/apex/apex_illustration.dart';
import 'package:gt7_companion/models/apex/catalog/figure_registry.dart';

void main() {
  test('Every reviewed placement has one exact source and a disposition', () {
    const change = 'C-APEX-INTERACTIVE-CATALOG';
    final active = Directory('.grace/changes/active/$change');
    final folder = active.existsSync()
        ? active
        : Directory('.grace/changes/archive/$change');
    final inventory = File('${folder.path}/catalog.tsv')
        .readAsLinesSync()
        .skip(1)
        .map((line) => line.split('\t'))
        .map(
          (row) => [row[3].split('/gt7/apex').last, row[4], row[6]].join('\t'),
        )
        .toList();
    final review = File(
      '${folder.path}/catalog-review.tsv',
    ).readAsLinesSync().skip(1).map((line) => line.split('\t')).toList();
    expect(review.map((row) => row.take(3).join('\t')), inventory);
    expect(inventory.toSet(), hasLength(inventory.length));
    expect(review.map((row) => row.first).toSet(), hasLength(93));
    final registered = <ApexCatalogFigure>{};
    final alignment = <ApexIllustration>{};
    for (final row in review) {
      final matches = ApexCatalogFigure.match(row[0], Uri.tryParse(row[2]));
      final original = ApexIllustration.match(row[0], Uri.tryParse(row[2]));
      expect(row[4], isNotEmpty);
      switch (row[3]) {
        case 'interactive':
          expect(
            matches != null || original != null,
            isTrue,
            reason: row.join(' '),
          );
          if (matches != null) expect(registered.add(matches), isTrue);
          if (original != null) expect(alignment.add(original), isTrue);
        case 'static':
        case 'no-image':
          expect(matches, isNull);
          expect(original, isNull);
        default:
          fail('Unresolved disposition: ${row.join(' ')}');
      }
    }
    expect(registered, unorderedEquals(ApexCatalogFigure.values));
    expect(alignment, unorderedEquals(ApexIllustration.values));
  });

  test('Exact official identity includes only reviewed localized variants', () {
    for (final figure in ApexCatalogFigure.values) {
      for (final id in [figure.imageId, ?figure.englishImageId]) {
        final path = '/images/c/$id.jpg';
        final uri = Uri.https('www.gran-turismo.com', path);
        expect(ApexCatalogFigure.match(figure.articlePath, uri), same(figure));
        expect(ApexCatalogFigure.match('/another/article', uri), isNull);
        expect(
          ApexCatalogFigure.match(
            figure.articlePath,
            Uri.https('example.org', path),
          ),
          isNull,
        );
        expect(
          ApexCatalogFigure.match(
            figure.articlePath,
            uri.replace(path: '$path.extra'),
          ),
          isNull,
        );
      }
    }
  });
}
