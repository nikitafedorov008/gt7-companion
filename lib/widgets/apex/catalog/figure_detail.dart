part of 'figure_painter.dart';

extension _FigureDetail on ApexCatalogPainter {
  void _caption(
    Canvas canvas,
    Offset at,
    String ru,
    String en, {
    Color color = ApexCatalogPainter._ink,
    TextAlign align = TextAlign.center,
    double maxWidth = 180,
    bool above = false,
  }) {
    final text = TextPainter(
      text: TextSpan(
        text: label?.call(ru, en) ?? en,
        style: TextStyle(
          color: color,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    text.paint(
      canvas,
      Offset(
        (at.dx - (align == TextAlign.center ? text.width / 2 : 0)).clamp(
          18.0,
          622.0 - text.width,
        ),
        at.dy - (above ? text.height : 0),
      ),
    );
    text.dispose();
  }

  void _callout(
    Canvas canvas,
    Offset feature,
    Offset anchor,
    String ru,
    String en,
  ) {
    final bend = Offset(anchor.dx, feature.dy);
    canvas.drawPoints(PointMode.polygon, [
      feature,
      bend,
      anchor,
    ], _stroke(ApexCatalogPainter._muted, 1.5));
    canvas.drawCircle(feature, 3, Paint()..color = ApexCatalogPainter._ink);
    final above = feature.dy > anchor.dy;
    _caption(canvas, anchor + Offset(0, above ? -5 : 5), ru, en, above: above);
  }

  void _steel(Canvas canvas, Path shape, Rect bounds) {
    canvas.drawPath(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFDAE4E9), Color(0xFF9DB3BD)],
        ).createShader(bounds),
    );
    canvas.drawPath(shape, _stroke(ApexCatalogPainter._ink, 2));
  }

  void _hatch(Canvas canvas, Path shape, Rect bounds) {
    canvas.save();
    canvas.clipPath(shape);
    final lines = _stroke(ApexCatalogPainter._ink.withValues(alpha: .22), 1);
    for (var x = bounds.left - bounds.height; x < bounds.right; x += 7) {
      canvas.drawLine(
        Offset(x, bounds.bottom),
        Offset(x + bounds.height, bounds.top),
        lines,
      );
    }
    canvas.restore();
  }

  void _section(Canvas canvas, Rect bounds) {
    final shape = Path()
      ..addRRect(RRect.fromRectAndRadius(bounds, const Radius.circular(3)));
    _steel(canvas, shape, bounds);
    _hatch(canvas, shape, bounds);
  }

  void _bearing(Canvas canvas, Offset at, double radius) {
    const ink = ApexCatalogPainter._ink;
    canvas.drawCircle(at, radius, Paint()..color = Colors.white);
    canvas.drawCircle(at, radius, _stroke(ink, 2));
    canvas.drawCircle(at, radius * .65, _stroke(ink, 1.6));
    canvas.drawCircle(at, radius * .26, Paint()..color = ink);
  }

  void _hub(Canvas canvas, Offset at, double radius, double rotation) {
    const ink = ApexCatalogPainter._ink;
    canvas.drawCircle(at, radius, Paint()..color = ink);
    canvas.drawCircle(at, radius * .83, _stroke(const Color(0xFF768C96), 1.2));
    canvas.drawCircle(
      at,
      radius * .71,
      Paint()..color = const Color(0xFFD9E5E9),
    );
    canvas.drawCircle(
      at,
      radius * .60,
      Paint()..color = const Color(0xFF536C78),
    );
    for (var i = 0; i < 6; i++) {
      final angle = rotation + i * math.pi / 3;
      final spoke = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        at + spoke * (radius * .20),
        at + spoke * (radius * .62),
        _stroke(const Color(0xFFD9E5E9), radius * .13),
      );
    }
    _bearing(canvas, at, radius * .20);
  }

  void _gear(Canvas canvas, Offset at, double radius, double angle, int teeth) {
    final path = Path()
      ..addPolygon([
        for (var i = 0; i < teeth * 4; i++)
          at +
              Offset(
                    math.cos(angle + i * math.pi / (teeth * 2)),
                    math.sin(angle + i * math.pi / (teeth * 2)),
                  ) *
                  (i % 4 == 1 || i % 4 == 2 ? radius : radius * .85),
      ], true);
    _steel(canvas, path, Rect.fromCircle(center: at, radius: radius));
    canvas.drawCircle(
      at,
      radius * .63,
      _stroke(ApexCatalogPainter._muted, 1.3),
    );
    _bearing(canvas, at, radius * .24);
  }

  void _springCoil(
    Canvas canvas,
    Offset start,
    Offset end,
    double radius,
    int turns,
  ) {
    final span = end - start;
    final normal = Offset(span.dy, -span.dx) / span.distance;
    final path = Path();
    for (var i = 0; i <= turns * 16; i++) {
      final p = i / (turns * 16);
      final at =
          start +
          span * p +
          normal * (radius * math.sin(p * turns * math.pi * 2));
      if (i == 0) {
        path.moveTo(at.dx, at.dy);
      } else {
        path.lineTo(at.dx, at.dy);
      }
    }
    canvas.drawPath(path, _stroke(ApexCatalogPainter._ink, 8));
    canvas.drawPath(path, _stroke(const Color(0xFF4B9DB0), 5));
  }

  void _road(Canvas canvas, double y, double left, double right) {
    final bound = Rect.fromLTRB(left, y, right, y + 14);
    final cut = Path()..addRect(bound);
    _hatch(canvas, cut, bound);
    canvas.drawLine(
      Offset(left, y),
      Offset(right, y),
      _stroke(ApexCatalogPainter._ink, 2),
    );
  }

  void _carSide(Canvas canvas, {double rearWing = 0}) {
    final shell = Path()
      ..moveTo(114, 219)
      ..lineTo(119, 185)
      ..quadraticBezierTo(139, 175, 222, 163)
      ..quadraticBezierTo(279, 110, 340, 112)
      ..quadraticBezierTo(399, 111, 457, 156)
      ..lineTo(511, 166)
      ..quadraticBezierTo(533, 171, 539, 197)
      ..lineTo(536, 221)
      ..close();
    _steel(canvas, shell, const Rect.fromLTRB(110, 110, 540, 223));
    final glass = Path()
      ..moveTo(247, 161)
      ..quadraticBezierTo(284, 123, 336, 123)
      ..quadraticBezierTo(386, 122, 425, 158)
      ..close();
    canvas.drawPath(glass, Paint()..color = const Color(0xFFA8C9D5));
    canvas.drawPath(glass, _stroke(ApexCatalogPainter._ink, 2));
    canvas.drawLine(
      const Offset(337, 126),
      const Offset(343, 161),
      _stroke(ApexCatalogPainter._ink, 4),
    );
    canvas.drawLine(
      const Offset(251, 175),
      const Offset(424, 175),
      _stroke(ApexCatalogPainter._muted, 2),
    );
    canvas.drawLine(
      const Offset(348, 176),
      const Offset(345, 209),
      _stroke(ApexCatalogPainter._muted, 1.4),
    );
    canvas.drawLine(
      const Offset(132, 184),
      const Offset(154, 182),
      _stroke(Colors.white, 5),
    );
    canvas.drawLine(
      const Offset(512, 177),
      const Offset(530, 180),
      _stroke(ApexCatalogPainter._accent, 5),
    );
    if (rearWing > 0) {
      canvas.drawLine(
        const Offset(504, 172),
        Offset(507, 172 - rearWing),
        _stroke(ApexCatalogPainter._ink, 4),
      );
      canvas.drawLine(
        Offset(480, 172 - rearWing),
        Offset(534, 165 - rearWing),
        _stroke(ApexCatalogPainter._blue, 6),
      );
    }
    _hub(canvas, const Offset(185, 218), 36, 0);
    _hub(canvas, const Offset(475, 218), 36, 0);
  }

  void _carPlan(Canvas canvas, Offset at, double angle, {double scale = 1}) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    final shell = Path()
      ..moveTo(-29, -7)
      ..quadraticBezierTo(-30, -14, -18, -16)
      ..lineTo(16, -16)
      ..quadraticBezierTo(31, -12, 31, 0)
      ..quadraticBezierTo(31, 12, 16, 16)
      ..lineTo(-18, 16)
      ..quadraticBezierTo(-30, 14, -29, 7)
      ..close();
    _steel(canvas, shell, const Rect.fromLTRB(-31, -16, 31, 16));
    for (final x in [-17.0, 17.0]) {
      for (final y in [-16.0, 16.0]) {
        final wheel = Rect.fromCenter(
          center: Offset(x, y),
          width: 10,
          height: 5,
        );
        canvas.drawRect(wheel, Paint()..color = ApexCatalogPainter._ink);
      }
    }
    final glass = Path()
      ..addPolygon(const [
        Offset(-12, -11),
        Offset(10, -11),
        Offset(17, -7),
        Offset(17, 7),
        Offset(10, 11),
        Offset(-12, 11),
        Offset(-17, 7),
        Offset(-17, -7),
      ], true);
    canvas.drawPath(glass, Paint()..color = const Color(0xFF99B7C2));
    canvas.drawPath(glass, _stroke(ApexCatalogPainter._ink, 1.3));
    canvas.drawLine(
      const Offset(26, -6),
      const Offset(26, 6),
      _stroke(Colors.white, 2),
    );
    canvas.restore();
  }
}
