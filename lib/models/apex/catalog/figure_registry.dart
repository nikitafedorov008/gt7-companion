// START_MODULE_CONTRACT
// PURPOSE: Match reviewed Apex figures to localized, qualitative explanations.
// SCOPE: Source identity, annotation coordinates and parameter conventions.
// DEPENDS: M-MODEL-APEX
// LINKS: M-APEX-INTERACTIVE-CATALOG, V-M-APEX-INTERACTIVE-CATALOG
// END_MODULE_CONTRACT
// START_MODULE_MAP
// ApexCatalogFigure - one reviewed figure and its annotation guides.
// ApexFigureKind - physical concept drawn by the companion painter.
// END_MODULE_MAP
import 'dart:math' as math;
import 'dart:ui';

import 'figure_motion.dart';
import 'figure_study.dart';

part 'figure_entries.dart';

enum ApexFigureKind {
  force,
  lever,
  spring,
  resonance,
  damping,
  piston,
  differential,
  limitedSlip,
  cam,
  camber,
  rotary,
  cycle,
  gearbox,
  discBrake,
  drumBrake,
  antiRoll,
  solidAxle,
  independentAxle,
  tire,
  downforce,
  flow,
  trajectory,
  graph,
  focus,
  temperature,
}

/// Points use the fraction of the source image width and height.
class ApexGuide {
  const ApexGuide(this.points, {this.oscillates = false, this.reverse = false});

  final List<Offset> points;
  final bool oscillates;
  final bool reverse;

  double position(double progress) {
    final fraction = oscillates
        ? (1 - math.cos(progress * 2 * math.pi)) / 2
        : progress;
    return reverse ? 1 - fraction : fraction;
  }
}

class ApexCatalogFigure {
  const ApexCatalogFigure({
    required this.articlePath,
    required this.imageId,
    required this.kind,
    required this.aspectRatio,
    required this.russianTitle,
    required this.englishTitle,
    required this.guides,
    this.englishImageId,
    this.englishAspectRatio,
  });

  final String articlePath, imageId, russianTitle, englishTitle;
  final ApexFigureKind kind;
  final double aspectRatio;
  final String? englishImageId;
  final double? englishAspectRatio;

  double aspectRatioFor(Uri image) =>
      englishAspectRatio != null && image.path.endsWith('/$englishImageId.jpg')
      ? englishAspectRatio!
      : aspectRatio;
  final List<ApexGuide> guides;

  ApexFigureMotion? get motion => ApexFigureMotion.forImage(imageId);

  List<ApexStudyStep>? get study => ApexFigureStudy.forImage(imageId);

  bool get reversesPlayback => switch (kind) {
    ApexFigureKind.force ||
    ApexFigureKind.lever ||
    ApexFigureKind.camber ||
    ApexFigureKind.discBrake ||
    ApexFigureKind.drumBrake ||
    ApexFigureKind.antiRoll ||
    ApexFigureKind.solidAxle ||
    ApexFigureKind.independentAxle ||
    ApexFigureKind.tire ||
    ApexFigureKind.downforce ||
    ApexFigureKind.focus ||
    ApexFigureKind.temperature => true,
    _ => false,
  };

  static const values = _figures;

  static ApexCatalogFigure? match(String articlePath, Uri? image) {
    if (image == null ||
        image.scheme != 'https' ||
        image.host != 'www.gran-turismo.com') {
      return null;
    }
    for (final entry in values) {
      if (entry.articlePath == articlePath &&
          (image.path == '/images/c/${entry.imageId}.jpg' ||
              (entry.englishImageId != null &&
                  image.path == '/images/c/${entry.englishImageId}.jpg'))) {
        return entry;
      }
    }
    return null;
  }
}
