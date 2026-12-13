part of 'figure_painter.dart';

extension _FigureContext on ApexCatalogPainter {
  static const _ink = ApexCatalogPainter._ink;
  static const _blue = ApexCatalogPainter._blue;
  static const _muted = ApexCatalogPainter._muted;
  static const _accent = ApexCatalogPainter._accent;
  static const _series = [_accent, _blue, Color(0xFF675D98), Color(0xFF976020)];

  void _roadTrajectory(Canvas canvas, double progress) {
    const area = Rect.fromLTWH(67, 45, 506, 242);
    final wheelTracks = figure.imageId == 'i1GYIArBtn1MycE';
    for (var i = 0; i < figure.guides.length; i++) {
      final (guide, path, metric) = _buildGuide(
        figure.guides[i],
        area.size,
        dashed: false,
      );
      canvas.save();
      canvas.translate(area.left, area.top);
      if (!wheelTracks && i == 0) {
        canvas.drawPath(path, _stroke(_muted.withValues(alpha: .4), 33));
        canvas.drawPath(path, _stroke(Colors.white, 26));
        canvas.drawPath(path, _stroke(const Color(0xFFCBD9DF), 22));
      }
      canvas.drawPath(path, _stroke(_series[i % _series.length], 2.8));
      final tangent = metric.getTangentForOffset(
        metric.length * guide.position(progress),
      );
      if (tangent != null) {
        if (wheelTracks) {
          canvas.drawCircle(tangent.position, 7, Paint()..color = Colors.white);
          canvas.drawCircle(
            tangent.position,
            5,
            Paint()..color = _series[i % _series.length],
          );
        } else {
          final sign = guide.reverse ? -1 : 1;
          final angle = math.atan2(
            tangent.vector.dy * sign,
            tangent.vector.dx * sign,
          );
          _carPlan(canvas, tangent.position, angle, scale: .57);
        }
      }
      canvas.restore();
    }
    _caption(
      canvas,
      const Offset(320, 297),
      wheelTracks ? 'Колея внутренних и внешних колёс' : 'Траектория движения',
      wheelTracks ? 'Inner and outer wheel tracks' : 'Vehicle path',
    );
  }

  void _chart(Canvas canvas, double progress) {
    switch (figure.englishTitle) {
      case 'Roll, pitch and yaw directions':
      case 'Front and rear oscillation phases':
      case 'In-phase and out-of-phase travel':
        canvas.save();
        canvas.translate(10, 63);
        canvas.scale(.54);
        _carSide(canvas);
        canvas.restore();
        _caption(canvas, const Offset(181, 254), 'Оси кузова', 'Body axes');
        _guideInset(
          canvas,
          progress,
          'Направление движения',
          'Direction of movement',
        );
        return;
      case 'Ignition spark timing':
        _section(canvas, const Rect.fromLTWH(168, 60, 40, 110));
        _section(canvas, const Rect.fromLTWH(149, 116, 78, 29));
        canvas.drawLine(
          const Offset(188, 166),
          const Offset(188, 184),
          _stroke(_ink, 6),
        );
        canvas.drawLine(
          const Offset(210, 165),
          const Offset(210, 192),
          _stroke(_ink, 6),
        );
        canvas.drawLine(
          const Offset(210, 192),
          const Offset(189, 192),
          _stroke(_ink, 6),
        );
        final spark = Path()
          ..moveTo(188, 184)
          ..lineTo(194, 185)
          ..lineTo(189, 189)
          ..lineTo(194, 191);
        canvas.drawPath(spark, _stroke(_accent, 3.3));
        _caption(
          canvas,
          const Offset(182, 246),
          'Свеча зажигания',
          'Spark plug',
        );
        _guideInset(canvas, progress, 'Момент искры', 'Spark timing');
        return;
      case 'Reversible heat cycle':
      case 'Forward and reverse processes':
      case 'Particle motion and temperature':
        for (final (x, color) in [
          (82.0, const Color(0xFFF0C29A)),
          (211.0, const Color(0xFFA7D0DF)),
        ]) {
          _box(canvas, Rect.fromLTWH(x, 106, 73, 99), fill: color);
          for (var i = 0; i < 7; i++) {
            final dx = (i * 17 + (progress * (x < 100 ? 62 : 29))) % 51;
            final dy = (i * 19 + progress * 14) % 76;
            canvas.drawCircle(
              Offset(x + 11 + dx, 116 + dy),
              3.5,
              Paint()..color = _ink,
            );
          }
        }
        _caption(canvas, const Offset(182, 247), 'Теплообмен', 'Heat transfer');
        _guideInset(canvas, progress, 'Последовательность', 'Sequence');
        return;
    }
    const area = Rect.fromLTRB(79, 40, 561, 272);
    canvas.drawRect(area, Paint()..color = Colors.white);
    final grid = _stroke(_muted.withValues(alpha: .40), 1.2);
    for (var i = 0; i <= 8; i++) {
      final x = area.left + area.width * i / 8;
      canvas.drawLine(Offset(x, area.top), Offset(x, area.bottom), grid);
    }
    for (var i = 0; i <= 6; i++) {
      final y = area.top + area.height * i / 6;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), grid);
    }
    canvas.drawLine(area.bottomLeft, area.topLeft, _stroke(_ink, 2));
    canvas.drawLine(area.bottomLeft, area.bottomRight, _stroke(_ink, 2));

    // Project the endpoints together. Preserve the relative shape and placement of
    // separate traces rather than stretching each independently to fill the chart.
    final points = figure.guides.expand((guide) => guide.points);
    final left = points.map((point) => point.dx).reduce(math.min);
    final right = points.map((point) => point.dx).reduce(math.max);
    final top = points.map((point) => point.dy).reduce(math.min);
    final bottom = points.map((point) => point.dy).reduce(math.max);
    final plotted = area.deflate(14);
    Offset project(Offset point) => Offset(
      left == right
          ? plotted.center.dx
          : plotted.left + (point.dx - left) * plotted.width / (right - left),
      top == bottom
          ? plotted.center.dy
          : plotted.top + (point.dy - top) * plotted.height / (bottom - top),
    );
    for (var i = 0; i < figure.guides.length; i++) {
      final guide = figure.guides[i];
      final samples = guide.points.map(project).toList();
      final path = Path()..addPolygon(samples, false);
      final metric = path.computeMetrics().first;
      final color = _series[i % _series.length];
      canvas.drawPath(path, _stroke(color, 3));
      for (final point in samples) {
        canvas.drawCircle(point, 3.1, Paint()..color = Colors.white);
        canvas.drawCircle(point, 3.1, _stroke(color, 1.6));
      }
      final cursor = metric.getTangentForOffset(
        metric.length * guide.position(progress),
      );
      if (cursor != null) {
        canvas.drawLine(
          cursor.position,
          Offset(cursor.position.dx, area.bottom),
          _stroke(color.withValues(alpha: .38), 1.4),
        );
        canvas.drawCircle(cursor.position, 7.4, Paint()..color = Colors.white);
        canvas.drawCircle(cursor.position, 5.2, Paint()..color = color);
      }
    }
    _caption(
      canvas,
      const Offset(320, 287),
      'Качественная зависимость',
      'Qualitative relationship',
    );
  }

  void _powerPath(Canvas canvas, double progress) {
    final article = figure.articlePath;
    final hybrid = article == '/review_mechanism/engine/05';
    final chassis =
        article.endsWith('/packaging/02') ||
        article.contains('/vehicle_qualities/');
    final valves =
        article.endsWith('/engine/02') ||
        article.endsWith('/force_energy_vibration/04');
    final brakes = article.endsWith('/brakes/01');
    final clutch = article.endsWith('/drive_system/02');
    final rotation = progress * 2 * math.pi;
    const center = Offset(185, 163);
    if (chassis) {
      _carPlan(canvas, center, 0, scale: 3.18);
      final title = figure.englishTitle;
      final rearEngine = title.startsWith('Rear');
      final midEngine = title.startsWith('Mid');
      final all = title.startsWith('All');
      final front =
          title.startsWith('Front-wheel') || title.contains('front drive');
      final engine = Offset(
        rearEngine
            ? 126
            : midEngine
            ? 168
            : 239,
        163,
      );
      final drive = Offset(front ? 239 : 131, 163);
      _section(canvas, Rect.fromCenter(center: engine, width: 31, height: 36));
      canvas.drawLine(engine, drive, _stroke(_blue, 7));
      for (final x in [drive.dx, if (all) 239.0]) {
        canvas.drawLine(Offset(x, 113), Offset(x, 213), _stroke(_blue, 5));
      }
      _bearing(canvas, drive, 12);
      _caption(canvas, const Offset(185, 247), 'Ведущие оси', 'Driven axles');
    } else if (hybrid) {
      _section(canvas, const Rect.fromLTWH(97, 101, 162, 54));
      for (var i = 0; i < 6; i++) {
        final cell = Rect.fromLTWH(104 + i * 25, 109, 20, 36);
        canvas.drawRRect(
          RRect.fromRectAndRadius(cell, const Radius.circular(3)),
          Paint()..color = const Color(0xFF80B5A8),
        );
      }
      _caption(canvas, const Offset(178, 67), 'Батарея', 'Battery');
      _gear(canvas, const Offset(147, 205), 31, rotation, 16);
      _gear(canvas, const Offset(205, 205), 31, -rotation, 16);
      _caption(
        canvas,
        const Offset(178, 250),
        'Мотор и генератор',
        'Motor and generator',
      );
    } else if (brakes) {
      _section(canvas, const Rect.fromLTWH(117, 126, 131, 61));
      final piston = 131 + 35 * progress;
      canvas.drawRect(
        Rect.fromLTRB(piston, 133, 245, 179),
        Paint()..color = const Color(0xFFA4D2DE),
      );
      _section(canvas, Rect.fromLTWH(piston - 10, 130, 13, 53));
      canvas.drawLine(
        Offset(91, 156),
        Offset(piston - 10, 156),
        _stroke(_ink, 6),
      );
      canvas.drawLine(
        const Offset(247, 156),
        const Offset(273, 156),
        _stroke(_blue, 5),
      );
      _caption(
        canvas,
        const Offset(178, 242),
        'Главный цилиндр',
        'Master cylinder',
      );
    } else if (clutch) {
      _section(canvas, const Rect.fromLTWH(102, 158, 171, 20));
      final plate = 220 - 52 * progress;
      _section(canvas, const Rect.fromLTWH(153, 105, 15, 126));
      _section(canvas, Rect.fromLTWH(plate, 112, 16, 112));
      _springCoil(
        canvas,
        Offset(plate + 17, 138),
        const Offset(273, 138),
        8,
        4,
      );
      _springCoil(
        canvas,
        Offset(plate + 17, 198),
        const Offset(273, 198),
        8,
        4,
      );
      _caption(
        canvas,
        const Offset(183, 247),
        'Диски сцепления',
        'Clutch plates',
      );
    } else {
      _section(canvas, const Rect.fromLTWH(89, 153, 179, 16));
      _gear(canvas, const Offset(134, 161), 36, rotation, 20);
      _gear(canvas, const Offset(201, 161), 36, -rotation, 20);
      _gear(canvas, const Offset(241, 206), 27, rotation * 1.33, 15);
      _caption(
        canvas,
        const Offset(183, 251),
        valves ? 'Привод ГРМ' : 'Шестерни и вал',
        valves ? 'Timing drive' : 'Gears and shaft',
      );
    }
    _guideInset(canvas, progress, 'Путь передачи', 'Transmission path');
  }

  void _flowField(Canvas canvas, double progress) {
    final article = figure.articlePath;
    final title = figure.englishTitle;
    final molecular =
        title.contains('particle') ||
        title.contains('Molecule') ||
        article.contains('the_efficient_engine') && !title.contains('cylinder');
    final compressor =
        article.endsWith('/engine/04') || article.endsWith('/engine/05');
    final vehicle =
        title.contains('car') ||
        title.contains('Vehicle') ||
        title.contains('body') ||
        title.toLowerCase().contains('wake');
    final wing =
        title.contains('wing') ||
        title.contains('Airfoil') ||
        title.contains('airfoil') ||
        title.contains('angle of attack');
    if (molecular) {
      _section(canvas, const Rect.fromLTWH(75, 78, 214, 173));
      const chamber = Rect.fromLTWH(87, 89, 190, 151);
      canvas.drawRect(chamber, Paint()..color = Colors.white);
      for (var i = 0; i < 14; i++) {
        final x = chamber.left + 12 + (i * 53 + progress * 63) % 161;
        final y = chamber.top + 13 + (i * 31 + progress * (12 + i)) % 124;
        canvas.drawCircle(
          Offset(x, y),
          4,
          Paint()..color = i.isEven ? _blue : _accent,
        );
        canvas.drawLine(
          Offset(x - 9, y + 3),
          Offset(x - 5, y + 2),
          _stroke(_muted, 1.7),
        );
      }
      _caption(
        canvas,
        const Offset(183, 261),
        'Движение частиц',
        'Particle motion',
      );
    } else if (compressor) {
      final volute = Path()
        ..moveTo(268, 87)
        ..lineTo(283, 124)
        ..lineTo(247, 147)
        ..cubicTo(267, 213, 207, 258, 154, 223)
        ..cubicTo(84, 188, 122, 97, 188, 115)
        ..close();
      _steel(canvas, volute, const Rect.fromLTWH(103, 83, 183, 149));
      _hub(canvas, const Offset(182, 176), 48, progress * math.pi * 2);
      _caption(canvas, const Offset(188, 257), 'Крыльчатка', 'Impeller');
    } else if (vehicle) {
      canvas.save();
      canvas.translate(16, 73);
      canvas.scale(.52);
      _carSide(canvas);
      canvas.restore();
      _caption(canvas, const Offset(183, 257), 'Кузов', 'Vehicle body');
    } else if (wing) {
      final profile = Path()
        ..moveTo(84, 155)
        ..cubicTo(97, 121, 176, 113, 279, 162)
        ..cubicTo(204, 159, 111, 182, 84, 155)
        ..close();
      _steel(canvas, profile, const Rect.fromLTWH(84, 117, 195, 63));
      _hatch(canvas, profile, const Rect.fromLTWH(84, 117, 195, 63));
      _caption(canvas, const Offset(183, 257), 'Профиль крыла', 'Wing section');
    } else if (figure.imageId == 'i1y7sUPCjiVDO') {
      const cylinder = Offset(183, 168);
      _steel(
        canvas,
        Path()..addOval(Rect.fromCircle(center: cylinder, radius: 42)),
        Rect.fromCircle(center: cylinder, radius: 42),
      );
      for (final side in [-1.0, 1.0]) {
        final flow = Path()
          ..moveTo(76, 168 + 22 * side)
          ..cubicTo(
            119,
            168 + 22 * side,
            123,
            107 + (1 + side) * 61,
            182,
            168 + 58 * side,
          )
          ..cubicTo(
            232,
            168 + 58 * side,
            233,
            168 + 22 * side,
            289,
            168 + 22 * side,
          );
        canvas.drawPath(flow, _stroke(_blue, 2.7));
        final metric = flow.computeMetrics().first;
        final dot = metric.getTangentForOffset(progress * metric.length);
        if (dot != null) {
          canvas.drawCircle(dot.position, 5, Paint()..color = _accent);
        }
      }
      _caption(
        canvas,
        const Offset(183, 249),
        'Поперечное сечение цилиндра',
        'Cylinder cross-section',
      );
    } else if (title.contains('cylinder') || title.contains('valves')) {
      _section(canvas, const Rect.fromLTWH(130, 120, 12, 111));
      _section(canvas, const Rect.fromLTWH(222, 120, 12, 111));
      _section(canvas, const Rect.fromLTWH(142, 185, 80, 25));
      for (final x in [157.0, 206.0]) {
        canvas.drawLine(Offset(x, 96), Offset(x, 147), _stroke(_ink, 5));
        canvas.drawLine(
          Offset(x - 8, 146),
          Offset(x + 8, 146),
          _stroke(_ink, 5),
        );
      }
      _caption(
        canvas,
        const Offset(183, 257),
        'Камера и клапаны',
        'Chamber and valves',
      );
    } else {
      _section(canvas, const Rect.fromLTWH(75, 114, 214, 17));
      _section(canvas, const Rect.fromLTWH(75, 192, 214, 17));
      for (var i = 0; i < 3; i++) {
        final y = 145.0 + i * 16;
        final x = 118.0 + ((progress * (i + 2) / 2) % 1) * 118;
        _arrow(canvas, Offset(x - 30, y), Offset(x, y));
      }
      _caption(
        canvas,
        const Offset(183, 257),
        'Сечение потока',
        'Flow section',
      );
    }
    _guideInset(canvas, progress, 'Направление потока', 'Flow direction');
  }

  void _guideInset(Canvas canvas, double progress, String ru, String en) {
    const panel = Rect.fromLTWH(313, 48, 286, 232);
    canvas.drawRRect(
      RRect.fromRectAndRadius(panel, const Radius.circular(10)),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(panel, const Radius.circular(10)),
      _stroke(_muted.withValues(alpha: .6), 1.3),
    );
    _caption(canvas, const Offset(456, 63), ru, en);
    final fitted = applyBoxFit(
      BoxFit.contain,
      Size(640, 640 / figure.aspectRatio),
      const Size(259, 172),
    ).destination;
    final area = Alignment.center.inscribe(
      fitted,
      const Rect.fromLTWH(326, 96, 260, 171),
    );
    canvas.save();
    canvas.translate(area.left, area.top);
    _guides(canvas, area.size, progress, subdued: false);
    canvas.restore();
  }
}
