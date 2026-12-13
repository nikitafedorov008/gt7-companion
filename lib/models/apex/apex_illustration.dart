// START_MODULE_CONTRACT
// PURPOSE: Identify verified alignment inserts and describe educational geometry.
// SCOPE: Exact source matching and angle conventions; no vehicle simulation.
// DEPENDS: none
// LINKS: M-MODEL-APEX, V-M-MODEL-APEX
// END_MODULE_CONTRACT
// START_MODULE_MAP
// ApexIllustration - official image identity, range and signed drawing angles.
// END_MODULE_MAP
import 'dart:math' as math;

enum ApexIllustration {
  toe('i1aUxscvrkyoaz', -5, 5, 0),
  caster('i1Qr0l29AKF8eSH', -12, 12, 6),
  camber('i1et0s6cgOfwg', -5, 5, -2),
  steeringAxis('i1d4h4GWya9jlSH', -16, 16, 8);

  const ApexIllustration(this.imageId, this.min, this.max, this.initial);
  final String imageId;
  final double min;
  final double max;
  final double initial;

  static ApexIllustration? match(String articlePath, Uri? image) {
    if (articlePath != '/review_mechanism/suspensions/03' ||
        image?.scheme != 'https' ||
        image?.host != 'www.gran-turismo.com') {
      return null;
    }
    for (final diagram in values) {
      if (image!.path == '/images/c/${diagram.imageId}.jpg') return diagram;
    }
    return null;
  }

  /// Exaggerated ×3. The total toe angle is shared equally by both wheels.
  /// Positive toe points their front edges inward.
  /// Front view: negative camber points the tops toward the vehicle centre.
  /// Side view: forward is left; positive caster leans the upper axis rearward.
  double leftRotation(double degrees) =>
      (switch (this) {
        toe => degrees / 2,
        camber => -degrees,
        caster || steeringAxis => degrees,
      }) *
      3 *
      math.pi /
      180;

  double rightRotation(double degrees) => -leftRotation(degrees);
}
