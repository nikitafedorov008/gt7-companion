// START_MODULE_CONTRACT
// PURPOSE: Draw qualitative Apex motion diagrams and source annotations.
// SCOPE: Paint only; the shared Apex reader controls playback and zoom.
// DEPENDS: M-APEX-INTERACTIVE-CATALOG
// LINKS: M-APEX-INTERACTIVE-CATALOG, V-M-APEX-INTERACTIVE-CATALOG
// END_MODULE_CONTRACT
// START_MODULE_MAP
// ApexCatalogPainter - independent vector diagram or guide layer over an original.
// END_MODULE_MAP
import 'dart:math' as math;
import 'dart:ui' show PathMetric, PointMode;

import 'package:flutter/material.dart';
import '../../../models/apex/catalog/figure_geometry.dart';
import '../../../models/apex/catalog/figure_motion.dart';
import '../../../models/apex/catalog/figure_registry.dart';

part 'figure_detail.dart';
part 'figure_context.dart';
part 'figure_assemblies.dart';
part 'figure_powertrain.dart';

class ApexCatalogPainter extends CustomPainter {
  ApexCatalogPainter({
    required this.figure,
    required this.animation,
    this.originalAspectRatio,
    this.label,
  }) : super(repaint: animation);

  final ApexCatalogFigure figure;
  final Animation<double> animation;
  final double? originalAspectRatio;
  final String Function(String, String)? label;
  Size? _guideSize;
  var _guideGeometry = <(ApexGuide, Path, PathMetric)>[];

  static const _ink = Color(0xFF253743);
  static const _muted = Color(0xFF8B9DA6);
  static const _accent = Color(0xFF91314D);
  static const _paper = Color(0xFFF2F6F8);
  static const _blue = Color(0xFF007C95);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final progress = animation.value;
    if (originalAspectRatio case final ratio?) {
      final fitted = applyBoxFit(
        BoxFit.contain,
        Size(640, 640 / ratio),
        size,
      ).destination;
      final area = Alignment.center.inscribe(fitted, Offset.zero & size);
      canvas.save();
      canvas.clipRect(area);
      canvas.translate(area.left, area.top);
      canvas.scale(area.width / 640);
      _guides(canvas, Size(640, 640 / ratio), progress);
      canvas.restore();
      return;
    }

    canvas.save();
    final scale = math.min(size.width / 640, size.height / 336);
    canvas.translate(
      (size.width - 640 * scale) / 2,
      (size.height - 336 * scale) / 2,
    );
    canvas.scale(scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 10, 620, 316),
        const Radius.circular(16),
      ),
      Paint()..color = _paper,
    );
    if (figure.motion case final motion?) {
      _assembly(canvas, motion, progress);
      canvas.restore();
      return;
    }
    switch (figure.kind) {
      case ApexFigureKind.force:
      case ApexFigureKind.lever:
        _force(canvas, progress);
      case ApexFigureKind.spring:
      case ApexFigureKind.resonance:
      case ApexFigureKind.damping:
        _suspension(canvas, progress);
      case ApexFigureKind.antiRoll:
      case ApexFigureKind.solidAxle:
      case ApexFigureKind.independentAxle:
        _axle(canvas, progress);
      case ApexFigureKind.piston:
        _piston(canvas, progress);
      case ApexFigureKind.discBrake:
      case ApexFigureKind.drumBrake:
        _brake(canvas, progress);
      case ApexFigureKind.differential:
      case ApexFigureKind.limitedSlip:
        _drive(canvas, progress);
      case ApexFigureKind.cam:
        _cam(canvas, progress);
      case ApexFigureKind.camber:
        _camber(canvas, progress);
      case ApexFigureKind.rotary:
        _rotary(canvas, progress);
      case ApexFigureKind.cycle:
        _cycle(canvas, progress);
      case ApexFigureKind.tire:
        _tire(canvas, progress);
      case ApexFigureKind.downforce:
        _downforce(canvas, progress);
      case ApexFigureKind.trajectory:
        _roadTrajectory(canvas, progress);
      case ApexFigureKind.graph:
        _chart(canvas, progress);
      case ApexFigureKind.gearbox:
        _powerPath(canvas, progress);
      case ApexFigureKind.flow:
        _flowField(canvas, progress);
      case ApexFigureKind.focus:
        _focus(canvas, progress);
      case ApexFigureKind.temperature:
        _temperature(canvas, progress);
    }
    canvas.restore();
  }

  void _guides(
    Canvas canvas,
    Size area,
    double progress, {
    bool subdued = true,
  }) {
    if (_guideSize != area) {
      _guideGeometry = [
        for (final guide in figure.guides)
          _buildGuide(guide, area, dashed: subdued),
      ];
      _guideSize = area;
    }
    canvas.save();
    canvas.clipRect(Offset.zero & area);
    for (final (guide, trace, metric) in _guideGeometry) {
      final tangent = metric.getTangentForOffset(
        metric.length * guide.position(progress),
      );
      if (tangent == null) continue;
      canvas.drawPath(trace, _stroke(Colors.white.withValues(alpha: .85), 6));
      canvas.drawPath(
        trace,
        _stroke(_accent.withValues(alpha: subdued ? .65 : 1), 2.4),
      );
      canvas.drawCircle(tangent.position, 8, Paint()..color = Colors.white);
      canvas.drawCircle(tangent.position, 5.3, Paint()..color = _accent);
    }
    canvas.restore();
  }

  (ApexGuide, Path, PathMetric) _buildGuide(
    ApexGuide guide,
    Size area, {
    required bool dashed,
  }) {
    final path = Path()
      ..addPolygon([
        for (final point in guide.points)
          Offset(point.dx * area.width, point.dy * area.height),
      ], false);
    final metric = path.computeMetrics().first;
    if (!dashed) return (guide, path, metric);

    // Leave gaps over the source so its own lines remain readable.
    final trace = Path();
    for (var offset = 0.0; offset < metric.length; offset += 13) {
      trace.addPath(
        metric.extractPath(offset, math.min(offset + 7, metric.length)),
        Offset.zero,
      );
    }
    return (guide, trace, metric);
  }

  void _force(Canvas canvas, double p) {
    final lever = figure.kind == ApexFigureKind.lever;
    if (!lever) {
      _road(canvas, 259, 56, 580);
      _carSide(canvas);
      _arrow(canvas, const Offset(317, 192), Offset(365 + p * 140, 192));
      _callout(
        canvas,
        const Offset(185, 252),
        const Offset(115, 275),
        'Контакт с дорогой',
        'Road contact',
      );
      return;
    }
    final x = 315 + 215 * p;
    _section(canvas, const Rect.fromLTWH(121, 194, 434, 25));
    final mount = Path()
      ..addPolygon(const [
        Offset(190, 204),
        Offset(147, 275),
        Offset(238, 275),
      ], true);
    _steel(canvas, mount, const Rect.fromLTRB(147, 204, 238, 275));
    _hatch(canvas, mount, const Rect.fromLTRB(147, 204, 238, 275));
    _bearing(canvas, const Offset(190, 208), 11);
    canvas.drawLine(const Offset(190, 166), Offset(x, 166), _stroke(_blue, 2));
    for (final mark in [190.0, x]) {
      canvas.drawLine(Offset(mark, 155), Offset(mark, 176), _stroke(_blue, 2));
    }
    _arrow(canvas, Offset(x, 60), Offset(x, 190));
    _caption(canvas, Offset(x, 31), 'Сила', 'Force');
    _caption(canvas, Offset((190 + x) / 2, 132), 'Плечо', 'Lever arm');
    _caption(canvas, const Offset(193, 281), 'Опора', 'Pivot');
  }

  void _suspension(Canvas canvas, double p) {
    final travel = switch (figure.kind) {
      ApexFigureKind.damping =>
        .5 - .5 * math.exp(-3 * p) * math.cos(4 * math.pi * p),
      ApexFigureKind.resonance =>
        .5 - (.12 + .36 * p) * math.cos(6 * math.pi * p),
      _ => figure.guides.first.position(p),
    };
    final top = 72 + travel * 61;
    const hub = Offset(271, 222);
    const pivot = Offset(466, 245);
    final mount = Offset(371, top);
    const lowerSeat = Offset(323, 187);
    _road(canvas, 290, 139, 529);
    final tower = Path()
      ..addPolygon([
        Offset(286, top - 27),
        Offset(354, top - 34),
        Offset(402, top - 35),
        Offset(463, top - 18),
        Offset(453, top + 9),
        Offset(294, top + 4),
      ], true);
    _steel(canvas, tower, Rect.fromLTRB(286, top - 35, 463, top + 9));
    _section(canvas, Rect.fromCenter(center: mount, width: 59, height: 13));
    final arm = Path()
      ..addPolygon([
        hub + const Offset(18, 5),
        pivot + const Offset(18, -13),
        pivot + const Offset(15, 9),
        hub + const Offset(15, 24),
      ], true);
    _steel(canvas, arm, const Rect.fromLTRB(280, 221, 484, 258));
    _bearing(canvas, pivot, 12);
    canvas.drawLine(mount, const Offset(302, 231), _stroke(_ink, 26));
    canvas.drawLine(
      mount,
      const Offset(302, 231),
      _stroke(const Color(0xFFC6D6DC), 19),
    );
    canvas.drawLine(lowerSeat, const Offset(300, 232), _stroke(_blue, 25));
    for (final at in [mount + const Offset(-4, 9), lowerSeat]) {
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 77, height: 13),
        Paint()..color = const Color(0xFF9FB7C1),
      );
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 77, height: 13),
        _stroke(_ink, 2),
      );
    }
    _springCoil(canvas, mount + const Offset(-5, 14), lowerSeat, 31, 5);
    _hub(canvas, hub, 66, 0);
    _callout(
      canvas,
      mount + (lowerSeat - mount) * .5 + const Offset(30, 0),
      const Offset(521, 51),
      'Пружина',
      'Coil spring',
    );
    _callout(
      canvas,
      const Offset(316, 203),
      const Offset(513, 194),
      'Амортизатор',
      'Damper',
    );
    _caption(canvas, const Offset(463, 263), 'Рычаг', 'Control arm');
    _arrow(canvas, const Offset(543, 172), Offset(543, 83 + travel * 45));
  }

  void _axle(Canvas canvas, double p) {
    final deflection = 32 * math.sin(2 * math.pi * p);
    final linked = figure.kind == ApexFigureKind.solidAxle;
    final independent = figure.kind == ApexFigureKind.independentAxle;
    final (left, right) = linked
        ? ApexFigureGeometry.solidAxle(
            const Offset(320, 225),
            174,
            deflection / 174,
          )
        : (
            Offset(146, 225 - deflection),
            Offset(494, independent ? 225 : 225 + deflection),
          );
    _section(canvas, const Rect.fromLTWH(207, 82, 226, 36));
    for (final (wheel, sign) in [(left, 1.0), (right, -1.0)]) {
      final mount = Offset(wheel.dx + sign * 90, 109);
      final lower = wheel + Offset(sign * 23, 3);
      canvas.drawLine(mount, lower, _stroke(_ink, 12));
      canvas.drawLine(mount, lower, _stroke(const Color(0xFFB6C7CE), 8));
      _springCoil(
        canvas,
        mount + (lower - mount) * .12,
        mount + (lower - mount) * .68,
        16,
        4,
      );
      _hub(canvas, wheel, 46, 0);
      _bearing(canvas, lower, 9);
      if (!linked) {
        final pivot = Offset(320 - sign * 52, 221);
        final arm = Path()
          ..addPolygon([
            lower,
            pivot + const Offset(0, -9),
            pivot + const Offset(0, 9),
            lower + const Offset(0, 11),
          ], true);
        _steel(canvas, arm, Rect.fromPoints(lower, pivot).inflate(11));
        _bearing(canvas, pivot, 8);
      }
    }
    if (linked) {
      canvas.drawLine(left, right, _stroke(_ink, 17));
      canvas.drawLine(left, right, _stroke(_blue, 11));
      _bearing(canvas, Offset.lerp(left, right, .5)!, 19);
    } else if (!independent) {
      final bar = Path()
        ..moveTo(left.dx + 35, left.dy)
        ..lineTo(227, 175)
        ..lineTo(413, 175)
        ..lineTo(right.dx - 35, right.dy);
      canvas.drawPath(bar, _stroke(_blue, 7));
      for (final x in [251.0, 389.0]) {
        _bearing(canvas, Offset(x, 175), 8);
      }
    }
    _caption(canvas, const Offset(320, 45), 'Подрамник', 'Subframe');
    _caption(
      canvas,
      const Offset(320, 277),
      linked
          ? 'Неразрезная ось'
          : independent
          ? 'Рычаги подвески'
          : 'Стабилизатор',
      linked
          ? 'Solid axle'
          : independent
          ? 'Control arms'
          : 'Anti-roll bar',
    );
  }

  void _piston(Canvas canvas, double p) {
    final a = p * 2 * math.pi;
    const crank = Offset(320, 259);
    final pin = crank + Offset(math.sin(a), -math.cos(a)) * 27;
    final piston = Offset(
      320,
      pin.dy - math.sqrt(108 * 108 - math.pow(pin.dx - crank.dx, 2)),
    );
    for (final x in [250.0, 374.0]) {
      _section(canvas, Rect.fromLTWH(x, 60, 16, 139));
    }
    _section(canvas, const Rect.fromLTWH(250, 53, 140, 19));
    final chamber = Rect.fromLTRB(266, 72, 374, piston.dy - 18);
    canvas.drawRect(
      chamber,
      Paint()
        ..color = _blue.withValues(
          alpha: .08 + .18 * (1 - chamber.height / 102).clamp(0, 1),
        ),
    );
    for (final valve in [282.0, 358.0]) {
      canvas.drawLine(Offset(valve, 38), Offset(valve, 75), _stroke(_ink, 5));
      canvas.drawLine(
        Offset(valve - 9, 75),
        Offset(valve + 9, 75),
        _stroke(_ink, 4),
      );
    }
    _gear(canvas, crank, 44, a, 20);
    canvas.drawLine(pin, piston, _stroke(_ink, 18));
    canvas.drawLine(pin, piston, _stroke(const Color(0xFFA9CAD6), 12));
    _section(canvas, Rect.fromCenter(center: piston, width: 104, height: 36));
    for (final ring in [-13.0, -8.0, -3.0]) {
      canvas.drawLine(
        piston + Offset(-51, ring),
        piston + Offset(51, ring),
        _stroke(_ink, 2),
      );
    }
    _bearing(canvas, piston + const Offset(0, 6), 7);
    _bearing(canvas, pin, 10);
    _callout(
      canvas,
      piston + const Offset(51, -5),
      const Offset(473, 133),
      'Поршень',
      'Piston',
    );
    _callout(
      canvas,
      Offset.lerp(pin, piston, .48)!,
      const Offset(154, 192),
      'Шатун',
      'Connecting rod',
    );
    _caption(canvas, const Offset(478, 254), 'Коленвал', 'Crankshaft');
    _caption(canvas, const Offset(320, 20), 'Клапаны', 'Valves');
  }

  void _brake(Canvas canvas, double p) {
    if (figure.kind == ApexFigureKind.drumBrake) {
      const centre = Offset(320, 168);
      canvas.drawCircle(centre, 114, Paint()..color = const Color(0xFFD4E1E6));
      for (final radius in [114.0, 102.0, 96.0]) {
        canvas.drawCircle(centre, radius, _stroke(_ink, 2.5));
      }
      _bearing(canvas, centre, 25);
      _section(canvas, const Rect.fromLTWH(280, 82, 80, 24));
      _section(canvas, const Rect.fromLTWH(294, 243, 52, 15));
      for (final side in [-1.0, 1.0]) {
        final offset = side * (10 + 8.5 * p);
        final arc = Rect.fromCircle(
          center: centre + Offset(offset, 0),
          radius: 69,
        );
        final start = side > 0 ? -1.11 : math.pi - 1.11;
        canvas.drawArc(arc, start, 2.22, false, _stroke(_ink, 20));
        canvas.drawArc(arc, start, 2.22, false, _stroke(_blue, 13));
        canvas.drawArc(
          arc.inflate(6),
          start,
          2.22,
          false,
          _stroke(const Color(0xFFD2A46F), 5),
        );
        _arrow(
          canvas,
          centre + Offset(side * 32, -63),
          centre + Offset(side * (53 + 14 * p), -63),
        );
      }
      _springCoil(canvas, const Offset(276, 231), const Offset(364, 231), 5, 6);
      _callout(
        canvas,
        const Offset(321, 94),
        const Offset(474, 70),
        'Цилиндр',
        'Wheel cylinder',
      );
      _callout(
        canvas,
        const Offset(407, 182),
        const Offset(519, 192),
        'Колодка',
        'Brake shoe',
      );
      _callout(
        canvas,
        const Offset(217, 224),
        const Offset(123, 243),
        'Барабан',
        'Drum',
      );
      return;
    }
    final floating = figure.imageId == 'i1UXmp2j7tuOdG';
    final bridgeShift = floating ? 18 * p : 0.0;
    final bridge = Path()
      ..moveTo(193, 198)
      ..lineTo(193, 109)
      ..quadraticBezierTo(193, 74, 229, 74)
      ..lineTo(411, 74)
      ..quadraticBezierTo(447, 74, 447, 109)
      ..lineTo(447, 198)
      ..lineTo(424, 198)
      ..lineTo(424, 115)
      ..lineTo(216, 115)
      ..lineTo(216, 198)
      ..close();
    const bridgeBounds = Rect.fromLTRB(193, 74, 447, 198);
    if (floating) {
      for (final x in [216.0, 414.0]) {
        _section(canvas, Rect.fromLTWH(x, 102, 54, 9));
      }
    }
    canvas.save();
    canvas.translate(-bridgeShift, 0);
    _steel(canvas, bridge, bridgeBounds);
    _hatch(canvas, bridge, bridgeBounds);
    canvas.restore();
    for (final x in [307.0, 326.0]) {
      _section(canvas, Rect.fromLTWH(x, 49, 7, 235));
    }
    for (var y = 55.0; y < 281; y += 17) {
      canvas.drawLine(Offset(314, y), Offset(326, y + 8), _stroke(_muted, 2));
    }
    for (final side in [-1.0, 1.0]) {
      final pad = Offset(ApexFigureGeometry.padCenter(p, side), 180);
      _section(canvas, Rect.fromCenter(center: pad, width: 12, height: 105));
      canvas.drawRect(
        Rect.fromCenter(
          center: pad - Offset(side * 8, 0),
          width: 5,
          height: 100,
        ),
        Paint()..color = const Color(0xFF915D32),
      );
      if (!floating || side < 0) {
        final piston = Offset(pad.dx + side * 27.5, 179);
        _section(
          canvas,
          Rect.fromCenter(center: piston, width: 43, height: 54),
        );
        for (final y in [162.0, 196.0]) {
          canvas.drawLine(
            Offset(piston.dx - 20, y),
            Offset(piston.dx + 20, y),
            _stroke(_blue, 3),
          );
        }
      } else {
        final finger = Path()
          ..moveTo(432 - bridgeShift, 114)
          ..lineTo(425 - bridgeShift, 173)
          ..lineTo(pad.dx + 6, 173);
        canvas.drawPath(finger, _stroke(_ink, 11));
        canvas.drawPath(finger, _stroke(const Color(0xFFA9BAC3), 7));
      }
      _arrow(
        canvas,
        Offset(pad.dx + side * 48, 226),
        Offset(pad.dx + side * 11, 226),
      );
    }
    _callout(
      canvas,
      const Offset(419, 87),
      const Offset(518, 55),
      'Суппорт',
      'Caliper',
    );
    _callout(
      canvas,
      const Offset(320, 278),
      const Offset(392, 286),
      'Диск',
      'Rotor',
    );
    _caption(
      canvas,
      const Offset(216, 246),
      floating ? 'Поршень' : 'Поршни',
      floating ? 'Piston' : 'Pistons',
    );
    _caption(canvas, const Offset(273, 269), 'Колодки', 'Pads');
  }

  void _drive(Canvas canvas, double p) {
    final lsd = figure.kind == ApexFigureKind.limitedSlip;
    final split = lsd ? .12 : .32;
    final rotation = p * 2 * math.pi;
    const centre = Offset(320, 172);
    _section(canvas, const Rect.fromLTWH(129, 160, 382, 24));
    _section(canvas, const Rect.fromLTWH(311, 55, 18, 75));
    final carrier = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(235, 109, 170, 127),
          const Radius.circular(42),
        ),
      );
    _steel(canvas, carrier, const Rect.fromLTWH(235, 109, 170, 127));
    _gear(canvas, centre, 66, rotation, 32);
    _gear(canvas, const Offset(320, 85), 29, -rotation * 2, 14);
    _gear(canvas, const Offset(277, 172), 25, rotation * (1 - split), 14);
    _gear(canvas, const Offset(363, 172), 25, rotation * (1 + split), 14);
    if (lsd) {
      for (final x in [239.0, 245.0, 251.0, 389.0, 395.0, 401.0]) {
        _section(canvas, Rect.fromLTWH(x, 142, 4, 60));
      }
    }
    _hub(canvas, const Offset(128, 172), 42, rotation * (1 - split));
    _hub(canvas, const Offset(512, 172), 42, rotation * (1 + split));
    _caption(canvas, const Offset(320, 25), 'Входной вал', 'Input shaft');
    _caption(
      canvas,
      const Offset(136, 231),
      'Внутреннее колесо',
      'Inside wheel',
    );
    _caption(canvas, const Offset(504, 231), 'Внешнее колесо', 'Outside wheel');
    _caption(
      canvas,
      const Offset(320, 270),
      lsd ? 'Пакеты фрикционов' : 'Сателлиты',
      lsd ? 'Clutch packs' : 'Planet gears',
    );
  }

  void _cam(Canvas canvas, double progress) {
    const shaft = Offset(320, 125);
    final angle = progress * 2 * math.pi;
    canvas.save();
    canvas.translate(shaft.dx, shaft.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      const Rect.fromLTRB(-30, -64, 30, 31),
      Paint()..color = _blue,
    );
    canvas.restore();
    _bearing(canvas, shaft, 14);
    _section(canvas, const Rect.fromLTWH(247, 200, 42, 70));
    _section(canvas, const Rect.fromLTWH(351, 200, 42, 70));
    final follower = shaft.dy + ApexFigureGeometry.camSupport(angle);
    final travel = follower - 156;
    _box(canvas, Rect.fromLTWH(286, follower, 68, 14));
    canvas.drawLine(
      Offset(320, 172 + travel),
      Offset(320, 242 + travel),
      _stroke(_ink, 10),
    );
    _springCoil(
      canvas,
      Offset(320, 182 + travel),
      const Offset(320, 247),
      23,
      5,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(320, 255 + travel), width: 60, height: 13),
      Paint()..color = _blue,
    );
    _callout(
      canvas,
      const Offset(349, 117),
      const Offset(464, 90),
      'Кулачок',
      'Cam lobe',
    );
    _callout(
      canvas,
      const Offset(320, 248),
      const Offset(157, 257),
      'Клапан',
      'Valve',
    );
  }

  void _camber(Canvas canvas, double progress) {
    final angle = -.24 * progress;
    const road = 267.0;
    final hub = Offset(
      322,
      road - ApexFigureGeometry.tireSupport(angle, 26, 82, 13),
    );
    final vertical = _stroke(_muted, 2);
    canvas.drawLine(
      const Offset(165, 267),
      const Offset(504, 267),
      _stroke(_ink, 4),
    );
    for (var y = 67.0; y < 266; y += 13) {
      canvas.drawLine(Offset(hub.dx, y), Offset(hub.dx, y + 6), vertical);
    }
    canvas.save();
    canvas.translate(hub.dx, hub.dy);
    canvas.rotate(angle);
    final tire = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-26, -82, 52, 164),
      const Radius.circular(13),
    );
    canvas.drawRRect(tire, Paint()..color = _ink);
    for (var y = -69.0; y <= 70; y += 13) {
      canvas.drawLine(Offset(-20, y), Offset(-7, y + 6), _stroke(_muted, 2));
      canvas.drawLine(Offset(20, y), Offset(7, y + 6), _stroke(_muted, 2));
    }
    for (final x in [-6.0, 6.0]) {
      canvas.drawLine(Offset(x, -76), Offset(x, 76), _stroke(_muted, 1.5));
    }
    canvas.restore();
    _road(canvas, 267, 165, 504);
    _callout(
      canvas,
      const Offset(322, 101),
      const Offset(461, 97),
      'Вертикаль',
      'Vertical reference',
    );
    _caption(canvas, const Offset(322, 287), 'Плоскость колеса', 'Wheel plane');
    canvas.drawArc(
      Rect.fromCircle(center: hub, radius: 102),
      -math.pi / 2 + angle,
      -angle,
      false,
      _stroke(_accent, 5),
    );
  }

  void _rotary(Canvas canvas, double progress) {
    const centre = Offset(320, 168);
    final radius = ApexFigureGeometry.rotorRadius;
    final boundary = Path();
    for (var i = 0; i <= 180; i++) {
      final a = i * 2 * math.pi / 180;
      final point = centre + ApexFigureGeometry.rotorHousing(a);
      if (i == 0) {
        boundary.moveTo(point.dx, point.dy);
      } else {
        boundary.lineTo(point.dx, point.dy);
      }
    }
    boundary.close();
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.scale(1.19);
    canvas.translate(-centre.dx, -centre.dy);
    _steel(canvas, boundary, const Rect.fromLTWH(167, 37, 306, 261));
    _hatch(canvas, boundary, const Rect.fromLTWH(167, 37, 306, 261));
    canvas.restore();
    canvas.drawPath(boundary, Paint()..color = Colors.white);
    canvas.drawPath(boundary, _stroke(_ink, 4));
    final a = progress * 2 * math.pi / 3;
    final rotorCentre = centre + ApexFigureGeometry.rotorOrbit(a);
    final body = Path();
    for (var i = 0; i < 3; i++) {
      final startAngle = a + i * 2 * math.pi / 3;
      final start = rotorCentre + radius(startAngle);
      final end = rotorCentre + radius(startAngle + 2 * math.pi / 3);
      final control =
          rotorCentre +
          ApexFigureGeometry.rotorFlankControl(startAngle + math.pi / 3);
      if (i == 0) body.moveTo(start.dx, start.dy);
      body.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    }
    body.close();
    canvas.save();
    canvas.clipPath(boundary);
    canvas.drawPath(body, Paint()..color = const Color(0xFFCCDCE4));
    canvas.drawPath(body, _stroke(_blue, 5));
    canvas.restore();
    _gear(canvas, rotorCentre, 24, a, 18);
    canvas.drawLine(centre, rotorCentre, _stroke(_accent, 5));
    for (var i = 0; i < 3; i++) {
      final tip = rotorCentre + radius(a + i * 2 * math.pi / 3);
      canvas.drawCircle(tip, 5, Paint()..color = _accent);
    }
    _callout(
      canvas,
      centre + ApexFigureGeometry.rotorHousing(-math.pi / 4) * 1.09,
      const Offset(506, 54),
      'Корпус',
      'Housing',
    );
    _callout(
      canvas,
      rotorCentre,
      const Offset(133, 239),
      'Эксцентрик',
      'Eccentric shaft',
    );
    final tip = [
      for (var i = 0; i < 3; i++) rotorCentre + radius(a + i * 2 * math.pi / 3),
    ].reduce((first, second) => first.dy > second.dy ? first : second);
    _callout(
      canvas,
      tip,
      const Offset(509, 257),
      'Уплотнения вершин',
      'Apex seals',
    );
  }

  void _cycle(Canvas canvas, double progress) {
    final stage = math.min(3, (progress * 4).floor());
    final (cycle, captions) = switch (figure.imageId) {
      'i1EsrXJs0YZ7RdB' => (
        ApexThermalCycle.carnot,
        const [
          ('Изотермическое расширение', 'Isothermal expansion'),
          ('Адиабатное расширение', 'Adiabatic expansion'),
          ('Изотермическое сжатие', 'Isothermal compression'),
          ('Адиабатное сжатие', 'Adiabatic compression'),
        ],
      ),
      'i1j6aNgTj0a3Mz' => (
        ApexThermalCycle.diesel,
        const [
          ('Адиабатное сжатие', 'Adiabatic compression'),
          ('Нагрев при постоянном давлении', 'Constant-pressure heating'),
          ('Адиабатное расширение', 'Adiabatic expansion'),
          ('Охлаждение при постоянном объёме', 'Constant-volume cooling'),
        ],
      ),
      _ => (
        ApexThermalCycle.otto,
        const [
          ('Адиабатное сжатие', 'Adiabatic compression'),
          ('Нагрев при постоянном объёме', 'Constant-volume heating'),
          ('Адиабатное расширение', 'Adiabatic expansion'),
          ('Охлаждение при постоянном объёме', 'Constant-volume cooling'),
        ],
      ),
    };
    const colors = [
      Color(0xFFE5A269),
      Color(0xFFF2CEA8),
      Color(0xFF9BCAD7),
      Color(0xFFC8E1EA),
    ];
    for (var i = 0; i < 4; i++) {
      final x = 50.0 + i * 144;
      final pistonY = cycle.pistonPosition(
        i,
        i == stage ? progress * 4 - stage : 1,
      );
      final chamber = Rect.fromLTRB(x + 14, 91, x + 106, pistonY);
      canvas.drawRect(
        chamber,
        Paint()..color = colors[i].withValues(alpha: .55),
      );
      _section(canvas, Rect.fromLTWH(x + 4, 80, 10, 169));
      _section(canvas, Rect.fromLTWH(x + 106, 80, 10, 169));
      _section(canvas, Rect.fromLTWH(x + 4, 80, 112, 11));
      _section(canvas, Rect.fromLTWH(x + 14, pistonY, 92, 16));
      for (final dy in [4.0, 9.0]) {
        canvas.drawLine(
          Offset(x + 14, pistonY + dy),
          Offset(x + 106, pistonY + dy),
          _stroke(_ink, 1.5),
        );
      }
      canvas.drawLine(
        Offset(x + 60, pistonY + 16),
        Offset(x + 60, 274),
        _stroke(_ink, 5),
      );
      _caption(
        canvas,
        Offset(x + 60, 278),
        '${i + 1}',
        '${i + 1}',
        color: i == stage ? _accent : _muted,
      );
      if (i == stage) {
        final frame = RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 6, 49, 132, 257),
          const Radius.circular(11),
        );
        canvas.drawRRect(frame, _stroke(_accent, 2.5));
        canvas.drawCircle(Offset(x + 60, 65), 6, Paint()..color = _accent);
      }
    }
    final (ru, en) = captions[stage];
    _caption(canvas, const Offset(320, 17), ru, en, maxWidth: 470);
  }

  void _tire(Canvas canvas, double progress) {
    final load = figure.guides.first.position(progress);
    final spread = 86 + 24 * load;
    final top = 95 + 36 * load;
    const road = 255.0;
    final left = 320 - spread;
    final right = 320 + spread;
    final section = Path()
      ..moveTo(left, road)
      ..cubicTo(135, 236, 150, top + 22, 233, top)
      ..quadraticBezierTo(320, top - 10, 407, top)
      ..cubicTo(490, top + 22, 505, 236, right, road)
      ..close();
    _steel(canvas, section, Rect.fromLTRB(145, top - 5, 495, road));
    _hatch(canvas, section, Rect.fromLTRB(145, top - 5, 495, road));
    final cavity = Path()
      ..moveTo(left + 15, road - 19)
      ..cubicTo(173, 227, 184, top + 40, 240, top + 21)
      ..quadraticBezierTo(320, top + 8, 400, top + 21)
      ..cubicTo(456, top + 40, 467, 227, right - 15, road - 19)
      ..close();
    canvas.drawPath(cavity, Paint()..color = Colors.white);
    canvas.drawPath(cavity, _stroke(_ink, 2.5));
    for (var x = left + 11; x < right; x += 18) {
      canvas.drawLine(
        Offset(x, road - 7),
        Offset(x + 5, road - 2),
        _stroke(_ink, 2),
      );
    }
    _road(canvas, road, 106, 534);
    canvas.drawLine(Offset(left, road), Offset(right, road), _stroke(_blue, 6));
    _arrow(canvas, const Offset(320, 49), Offset(320, top - 9));
    _callout(
      canvas,
      const Offset(190, 207),
      const Offset(96, 167),
      'Боковина',
      'Sidewall',
    );
    _caption(canvas, const Offset(320, 277), 'Пятно контакта', 'Contact patch');
  }

  void _downforce(Canvas canvas, double progress) {
    _road(canvas, 257, 82, 559);
    _carSide(canvas, rearWing: 26);
    for (var i = 0; i < figure.guides.length; i++) {
      final guide = figure.guides[i];
      final distance = (guide.points.last - guide.points.first).distance;
      final x = i == 0 ? 185.0 : 475.0;
      _arrow(
        canvas,
        Offset(x, 143 - distance * (70 + 240 * progress)),
        Offset(x, 146),
      );
    }
    _caption(canvas, const Offset(185, 275), 'Передняя ось', 'Front axle');
    _caption(canvas, const Offset(475, 275), 'Задняя ось', 'Rear axle');
  }

  void _temperature(Canvas canvas, double progress) {
    const bar = Rect.fromLTWH(91, 186, 458, 32);
    const spectrum = [
      Color(0xFFF0713B),
      Color(0xFFFFDC9F),
      Color(0xFFEFF3F4),
      Color(0xFF5793DD),
    ];
    final gradient = Paint()
      ..shader = const LinearGradient(colors: spectrum).createShader(bar);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, const Radius.circular(6)),
      gradient,
    );
    final swatch = switch (progress) {
      < 1 / 3 => Color.lerp(spectrum[0], spectrum[1], progress * 3)!,
      < 2 / 3 => Color.lerp(spectrum[1], spectrum[2], progress * 3 - 1)!,
      _ => Color.lerp(spectrum[2], spectrum[3], progress * 3 - 2)!,
    };
    canvas.drawCircle(
      const Offset(320, 92),
      48,
      Paint()..color = swatch.withValues(alpha: .24),
    );
    canvas.drawCircle(const Offset(320, 92), 31, Paint()..color = swatch);
    canvas.drawCircle(const Offset(320, 92), 31, _stroke(_ink, 1.5));
    _section(canvas, const Rect.fromLTWH(306, 116, 28, 17));
    for (var tick = 0; tick <= 8; tick++) {
      final x = bar.left + bar.width * tick / 8;
      canvas.drawLine(
        Offset(x, 220),
        Offset(x, tick.isEven ? 229 : 224),
        _stroke(_ink, 1.6),
      );
    }
    final x = bar.left + bar.width * progress;
    _arrow(canvas, Offset(x, 151), Offset(x, 180));
    _caption(canvas, const Offset(122, 249), 'Теплее', 'Warmer');
    _caption(canvas, const Offset(320, 249), 'Нейтральнее', 'More neutral');
    _caption(canvas, const Offset(518, 249), 'Холоднее', 'Cooler');
  }

  void _focus(Canvas canvas, double p) {
    const lens = Offset(185, 163);
    final plane = 292 + 245 * p;
    final depth = 22 + 38 * p;
    final focusBand = Rect.fromLTRB(
      plane - depth,
      77,
      math.min(582, plane + depth),
      260,
    );
    canvas.drawRect(focusBand, Paint()..color = _blue.withValues(alpha: .13));
    _section(canvas, const Rect.fromLTWH(76, 84, 13, 158));
    final glass = Path()
      ..moveTo(185, 87)
      ..quadraticBezierTo(227, 163, 185, 237)
      ..quadraticBezierTo(143, 163, 185, 87)
      ..close();
    canvas.drawPath(glass, Paint()..color = const Color(0xFFB4D8E4));
    canvas.drawPath(glass, _stroke(_ink, 2));
    canvas.drawLine(
      const Offset(63, 163),
      const Offset(580, 163),
      _stroke(_muted, 1.5),
    );
    const sensorX = 89.0;
    const objectY = 119.0;
    final imageY =
        lens.dy +
        ApexFigureGeometry.imageHeight(
          objectY - lens.dy,
          plane - lens.dx,
          lens.dx - sensorX,
        );
    for (final y in [122.0, lens.dy, 202.0]) {
      final beam = Path()
        ..moveTo(plane, objectY)
        ..lineTo(lens.dx, y)
        ..lineTo(sensorX, imageY);
      canvas.drawPath(beam, _stroke(_blue.withValues(alpha: .7), 2));
    }
    for (final x in [291.0, 409.0, 532.0]) {
      final sharp = focusBand.left < x && x < focusBand.right;
      final pin = Path()
        ..moveTo(x, 231)
        ..lineTo(x, 209)
        ..lineTo(x - 11, 209)
        ..lineTo(x, 194)
        ..lineTo(x + 11, 209)
        ..lineTo(x, 209);
      canvas.drawPath(pin, _stroke(sharp ? _ink : _muted, 2));
    }
    canvas.drawLine(Offset(plane, 82), Offset(plane, 245), _stroke(_accent, 3));
    _caption(canvas, const Offset(83, 264), 'Матрица', 'Sensor');
    _caption(canvas, const Offset(186, 264), 'Объектив', 'Lens');
    _caption(
      canvas,
      Offset(focusBand.center.dx, 264),
      'Глубина резкости',
      'Depth of field',
    );
  }

  void _box(Canvas canvas, Rect rect, {Color fill = Colors.white}) {
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(7));
    canvas.drawRRect(shape, Paint()..color = fill);
    canvas.drawRRect(shape, _stroke(_ink, 2));
  }

  void _arrow(Canvas canvas, Offset start, Offset end) {
    final delta = end - start;
    if (delta.distance < 1) return;
    final direction = delta / delta.distance;
    final perpendicular = Offset(-direction.dy, direction.dx);
    final pen = _stroke(_accent, 4);
    canvas.drawLine(start, end, pen);
    canvas.drawLine(end, end - direction * 13 + perpendicular * 7, pen);
    canvas.drawLine(end, end - direction * 13 - perpendicular * 7, pen);
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(covariant ApexCatalogPainter oldDelegate) =>
      figure != oldDelegate.figure ||
      animation != oldDelegate.animation ||
      label != oldDelegate.label ||
      originalAspectRatio != oldDelegate.originalAspectRatio;
}
