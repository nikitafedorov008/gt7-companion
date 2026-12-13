part of 'figure_painter.dart';

extension _FigureAssemblies on ApexCatalogPainter {
  static const _ink = ApexCatalogPainter._ink;
  static const _blue = ApexCatalogPainter._blue;
  static const _accent = ApexCatalogPainter._accent;
  static const _muted = ApexCatalogPainter._muted;
  static const _metal = Color(0xFFAEC5CF);

  void _assembly(Canvas canvas, ApexFigureMotion motion, double progress) {
    final angle = progress * 2 * math.pi;
    switch (motion) {
      case ApexFigureMotion.strut:
        _suspension(canvas, progress);
      case ApexFigureMotion.timing:
        _timingAssembly(canvas, angle * 2);
      case ApexFigureMotion.suspensionPhase:
      case ApexFigureMotion.suspensionModes:
      case ApexFigureMotion.unsprungBump:
      case ApexFigureMotion.unsprungDrive:
        _wheelAndBody(canvas, motion, progress);
      case ApexFigureMotion.twoMass:
        _twoMassSuspension(canvas, angle);
      case ApexFigureMotion.longitudinalSpring:
        _springMass(canvas, angle);
      case ApexFigureMotion.slip:
        _tyreSlip(canvas, progress);
      case ApexFigureMotion.inline:
      case ApexFigureMotion.vEngine:
      case ApexFigureMotion.boxer:
      case ApexFigureMotion.wEngine:
      case ApexFigureMotion.compression:
        _cylinderAssembly(canvas, motion, angle);
      case ApexFigureMotion.supercharger:
      case ApexFigureMotion.turbo:
      case ApexFigureMotion.compressor:
        _boostAssembly(canvas, motion, angle);
      case ApexFigureMotion.hybridOverview:
      case ApexFigureMotion.hybridElectric:
      case ApexFigureMotion.hybridCruise:
      case ApexFigureMotion.hybridBoost:
      case ApexFigureMotion.hybridRegen:
      case ApexFigureMotion.hybridCharge:
      case ApexFigureMotion.hybridSeries:
      case ApexFigureMotion.hybridParallel:
      case ApexFigureMotion.hybridSplit:
        _hybridAssembly(canvas, motion, angle);
      case ApexFigureMotion.liftedLoad:
        _liftedLoad(canvas, progress);
      case ApexFigureMotion.openDiff:
      case ApexFigureMotion.slippingDiff:
      case ApexFigureMotion.limitedDiff:
      case ApexFigureMotion.clutchDiff:
        _differentialAssembly(canvas, motion, progress);
      case ApexFigureMotion.hydraulicBrake:
        _hydraulicAssembly(canvas, progress);
      case ApexFigureMotion.ports:
        _valveAssembly(canvas, angle);
      case ApexFigureMotion.bodyRoll:
        _rollAssembly(canvas, progress);
    }
  }

  void _timingAssembly(Canvas canvas, double angle) {
    const lower = Offset(300, 242);
    const upper = Offset(300, 94);
    const upperRadius = 53.0;
    const lowerRadius = upperRadius / 2;
    final contact = math.asin((upperRadius - lowerRadius) / (lower - upper).dy);
    final belt = Path()
      ..arcTo(
        Rect.fromCircle(center: upper, radius: upperRadius),
        math.pi - contact,
        math.pi + 2 * contact,
        true,
      )
      ..arcTo(
        Rect.fromCircle(center: lower, radius: lowerRadius),
        contact,
        math.pi - 2 * contact,
        false,
      )
      ..close();
    canvas.drawPath(belt, _stroke(_ink, 10));
    final metric = belt.computeMetrics().first;
    // One crank revolution advances one crank circumference along the belt.
    final teeth = (metric.length / 9).round();
    final pitch = metric.length / teeth;
    final shift = angle * lowerRadius;
    for (var i = 0; i < teeth; i++) {
      final tooth = metric.getTangentForOffset(
        (i * pitch + shift) % metric.length,
      );
      if (tooth != null) {
        canvas.drawCircle(tooth.position, 2.4, Paint()..color = Colors.white);
      }
    }
    _gear(canvas, upper, 52, angle / 2, 32);
    _gear(canvas, lower, 26, angle, 16);
    _callout(canvas, upper, const Offset(470, 67), 'Распредвал', 'Camshaft');
    _callout(canvas, lower, const Offset(470, 224), 'Коленвал', 'Crankshaft');
    _caption(canvas, const Offset(137, 154), 'Ремень ГРМ', 'Timing belt');
  }

  void _springMass(Canvas canvas, double angle) {
    final x = 437 + 44 * math.sin(angle);
    _section(canvas, const Rect.fromLTWH(122, 68, 18, 188));
    _road(canvas, 241, 135, 543);
    _springCoil(canvas, const Offset(141, 144), Offset(x - 45, 144), 17, 9);
    _section(canvas, const Rect.fromLTWH(140, 188, 116, 28));
    canvas.drawLine(
      const Offset(205, 202),
      Offset(x - 44, 202),
      _stroke(_blue, 8),
    );
    _section(
      canvas,
      Rect.fromCenter(center: Offset(x, 174), width: 88, height: 126),
    );
    _caption(canvas, const Offset(256, 99), 'Пружина', 'Spring');
    _caption(canvas, const Offset(240, 257), 'Амортизатор', 'Damper');
    _caption(canvas, Offset(x, 152), 'Груз', 'Mass');
  }

  void _wheelAndBody(Canvas canvas, ApexFigureMotion motion, double p) {
    if (motion == ApexFigureMotion.unsprungDrive) {
      _wheelInertiaComparison(canvas, p);
      return;
    }
    if (motion == ApexFigureMotion.unsprungBump) {
      _bumpComparison(canvas, p);
      return;
    }
    final modes = motion == ApexFigureMotion.suspensionModes;
    final stage = modes ? (p * 3).floor().clamp(0, 2) : 0;
    final fraction = modes ? p * 3 - stage : p;
    final angle = fraction * 2 * math.pi;
    final front = math.sin(angle);
    final rear = math.sin(
      angle - (modes ? [0, math.pi, math.pi / 2][stage] : math.pi / 2),
    );
    final frontWheel = Offset(201, 217 - front * 31);
    final rearWheel = Offset(439, 217 - rear * 31);
    final leftMount = Offset(201, 97 - math.sin(angle - .8) * 10);
    final rightMount = Offset(
      439,
      97 -
          math.sin(
                angle -
                    (modes ? [0, math.pi, math.pi / 2][stage] : math.pi / 2) -
                    .8,
              ) *
              10,
    );
    final beam = Path()
      ..addPolygon([
        leftMount + const Offset(-38, -26),
        rightMount + const Offset(38, -26),
        rightMount + const Offset(38, 11),
        leftMount + const Offset(-38, 11),
      ], true);
    _steel(canvas, beam, const Rect.fromLTWH(160, 55, 320, 78));
    for (final (wheel, mount) in [
      (frontWheel, leftMount),
      (rearWheel, rightMount),
    ]) {
      final upper = mount + const Offset(0, 12);
      final lower = wheel - const Offset(0, 12);
      canvas.drawLine(upper, lower, _stroke(_muted, 8));
      _springCoil(canvas, upper, lower, 16, 5);
      _hub(canvas, wheel, 34, angle * .5);
      final contact = wheel.translate(0, 34);
      _road(canvas, contact.dy, contact.dx - 51, contact.dx + 51);
    }
    _caption(canvas, const Offset(320, 27), 'Кузов', 'Body');
    _caption(
      canvas,
      const Offset(320, 285),
      modes
          ? ['Синфазный ход', 'Противофазный ход', 'Смешанный ход'][stage]
          : 'Ход колёс',
      modes
          ? ['In-phase travel', 'Out-of-phase travel', 'Mixed travel'][stage]
          : 'Wheel travel',
    );
  }

  void _twoMassSuspension(Canvas canvas, double angle) {
    final bodyY = 80 + 12 * math.sin(angle);
    final tilt = .065 * math.sin(angle * 2);
    canvas.save();
    canvas.translate(355, bodyY);
    canvas.rotate(tilt);
    _section(canvas, const Rect.fromLTWH(-152, -16, 304, 32));
    canvas.restore();
    for (final side in [-1.0, 1.0]) {
      final x = 355 + 100 * side;
      final mount = Offset(x, bodyY + 16 + 100 * side * tilt);
      final hub = Offset(x, 198 + 12 * math.sin(angle * 3 + side * .9));
      final lowerMount = hub.translate(0, -12);
      canvas.drawLine(
        mount.translate(20, 0),
        lowerMount.translate(20, 0),
        _stroke(_muted, 5),
      );
      _springCoil(canvas, mount, lowerMount, 12, 5);
      _section(canvas, Rect.fromCenter(center: hub, width: 72, height: 26));
      _springCoil(canvas, hub.translate(0, 14), Offset(x, 268), 13, 4);
    }
    _road(canvas, 269, 205, 508);
    _caption(canvas, const Offset(355, 32), 'Кузов', 'Sprung mass');
    _callout(
      canvas,
      const Offset(218, 127),
      const Offset(140, 111),
      'Подвеска',
      'Suspension',
    );
    _callout(
      canvas,
      Offset(219, 198 + 12 * math.sin(angle * 3 - .9)),
      const Offset(130, 178),
      'Неподресс. масса',
      'Unsprung mass',
    );
    _callout(
      canvas,
      const Offset(242, 240),
      const Offset(153, 233),
      'Шина',
      'Tyre',
    );
  }

  void _wheelInertiaComparison(Canvas canvas, double progress) {
    for (final (index, row) in [112.0, 239.0].indexed) {
      final light = index == 0;
      final travel = (light ? 294.0 : 195.0) * progress * progress;
      final front = Offset(165 + travel, row);
      final rear = front.translate(-78, 0);
      const radius = 22.0;
      _road(canvas, row + radius, 48, 555);
      _section(
        canvas,
        Rect.fromLTRB(rear.dx - 27, row - 41, front.dx + 30, row - 13),
      );
      for (final wheel in [rear, front]) {
        _hub(canvas, wheel, radius, travel / radius);
      }
      _arrow(canvas, front.translate(36, -9), front.translate(85, -9));
      _caption(
        canvas,
        Offset(320, row - 74),
        light ? 'Лёгкие колёса' : 'Тяжёлые колёса',
        light ? 'Lighter wheels' : 'Heavier wheels',
      );
    }
  }

  void _bumpComparison(Canvas canvas, double p) {
    double bump(double position) =>
        28 * math.exp(-math.pow((position - .4) / .15, 2));
    final rise = bump(p);
    for (final (i, center) in [193.0, 447.0].indexed) {
      final light = i == 0;
      final hubY = 222.0 - (light ? rise : math.max(rise, .86 * bump(p - .11)));
      final mount = Offset(center, 101 - bump(p - .07) * .13);
      _section(canvas, Rect.fromCenter(center: mount, width: 106, height: 33));
      canvas.drawLine(mount, Offset(center, hubY), _stroke(_muted, 8));
      _springCoil(
        canvas,
        mount.translate(0, 15),
        Offset(center, hubY - 12),
        16,
        6,
      );
      _hub(canvas, Offset(center, hubY), 34, p * math.pi * 2);
      final road = Path();
      for (var j = 0; j <= 45; j++) {
        final x = center - 90 + j * 4;
        final y = 256 - bump(p + (x - center) / 145);
        if (j == 0) {
          road.moveTo(x, y);
        } else {
          road.lineTo(x, y);
        }
      }
      canvas.drawPath(road, _stroke(_ink, 3));
      _caption(
        canvas,
        Offset(center, 276),
        light ? 'Легче' : 'Тяжелее',
        light ? 'Lower unsprung mass' : 'Higher unsprung mass',
      );
    }
    _caption(
      canvas,
      const Offset(320, 26),
      'Одна и та же неровность',
      'Same road bump',
    );
  }

  void _tyreSlip(Canvas canvas, double p) {
    if (figure.imageId == 'i1gTC6u5EpTaTcc') {
      _road(canvas, 260, 153, 521);
      const rim = Rect.fromLTWH(236, 77, 168, 46);
      _section(canvas, rim);
      final shift = 44 * p;
      final section = Path()
        ..moveTo(242, 107)
        ..cubicTo(185, 170, 223 + shift, 254, 242 + shift, 260)
        ..lineTo(398 + shift, 260)
        ..cubicTo(443 + shift, 244, 459, 161, 398, 107)
        ..close();
      _steel(canvas, section, Rect.fromLTWH(184, 105, 320, 155));
      canvas.drawLine(
        Offset(242 + shift, 260),
        Offset(398 + shift, 260),
        _stroke(_blue, 5),
      );
      canvas.drawLine(
        const Offset(320, 71),
        const Offset(320, 267),
        _stroke(_muted, 1.4),
      );
      _arrow(canvas, const Offset(320, 54), Offset(360 + shift, 54));
      _caption(
        canvas,
        const Offset(467, 28),
        'Боковая нагрузка',
        'Lateral load',
      );
      _caption(
        canvas,
        const Offset(320, 280),
        'Смещение пятна контакта',
        'Contact patch deflection',
      );
      return;
    }
    const pivot = Offset(303, 169);
    final yaw = .36 * p;
    final heading = Offset(math.sin(yaw), -math.cos(yaw));
    final travel = _stroke(_accent, 2.5);
    canvas.drawLine(pivot.translate(0, -112), pivot.translate(0, 111), travel);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(yaw);
    final tread = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-52, -79, 104, 158),
      const Radius.circular(19),
    );
    canvas.drawRRect(tread, Paint()..color = _ink);
    for (var y = -64.0; y < 71; y += 18) {
      final shift = (y + 64) / 140 * p * 16;
      canvas.drawLine(
        Offset(-43 + shift, y),
        Offset(-8 + shift, y + 8),
        _stroke(_metal, 3),
      );
      canvas.drawLine(
        Offset(43, y),
        Offset(8 + shift, y + 8),
        _stroke(_metal, 3),
      );
    }
    canvas.restore();
    _arrow(canvas, pivot + heading * 79, pivot + heading * 119);
    _caption(
      canvas,
      const Offset(136, 260),
      'Направление движения',
      'Direction of travel',
    );
    _caption(canvas, const Offset(472, 64), 'Плоскость колеса', 'Wheel plane');
  }

  void _cylinderAssembly(Canvas canvas, ApexFigureMotion motion, double angle) {
    final compression = motion == ApexFigureMotion.compression;
    final banks = switch (motion) {
      ApexFigureMotion.inline => const [-105.0, -35.0, 35.0, 105.0],
      ApexFigureMotion.vEngine => const [-.55, .55],
      ApexFigureMotion.boxer => const [-math.pi / 2, math.pi / 2],
      ApexFigureMotion.wEngine => const [-.92, -.32, .32, .92],
      _ => const [0.0],
    };
    final inline = motion == ApexFigureMotion.inline;
    final centre = Offset(320, motion == ApexFigureMotion.boxer ? 166 : 255);
    if (inline) {
      _section(canvas, const Rect.fromLTWH(202, 246, 236, 20));
    }
    for (var i = 0; i < banks.length; i++) {
      final axis = inline ? 0.0 : banks[i];
      final crank = inline ? centre.translate(banks[i], 0) : centre;
      canvas.save();
      canvas.translate(crank.dx, crank.dy);
      canvas.rotate(axis);
      const crankRadius = 22.0;
      const rodLength = 104.0;
      final phase = switch (motion) {
        ApexFigureMotion.inline => angle + (i == 1 || i == 2 ? math.pi : 0),
        ApexFigureMotion.boxer => angle,
        _ => angle - axis,
      };
      final (pin, pistonY) = ApexFigureGeometry.sliderCrank(
        phase,
        crankRadius,
        rodLength,
      );
      final tubeWidth = motion == ApexFigureMotion.wEngine ? 44.0 : 56.0;
      final left = -tubeWidth / 2;
      final right = tubeWidth / 2;
      for (final x in [left - 5, right]) {
        _section(canvas, Rect.fromLTWH(x, -158, 5, 86));
      }
      _section(canvas, Rect.fromLTWH(left - 5, -164, tubeWidth + 10, 7));
      if (compression) {
        canvas.drawRect(
          Rect.fromLTRB(left, -156, right, pistonY - 9),
          Paint()..color = const Color(0xFF8EC3D1),
        );
      }
      canvas.drawLine(Offset.zero, pin, _stroke(_ink, 13));
      canvas.drawLine(pin, Offset(0, pistonY), _stroke(_ink, 11));
      canvas.drawLine(pin, Offset(0, pistonY), _stroke(_metal, 7));
      _section(
        canvas,
        Rect.fromCenter(
          center: Offset(0, pistonY),
          width: tubeWidth - 2,
          height: 20,
        ),
      );
      for (final y in [pistonY - 7, pistonY - 3]) {
        canvas.drawLine(
          Offset(left + 2, y),
          Offset(right - 2, y),
          _stroke(_blue, 1.8),
        );
      }
      _bearing(canvas, pin, 6);
      canvas.restore();
    }
    _bearing(canvas, centre, 11);
    _caption(
      canvas,
      const Offset(320, 300),
      'Коленвал и шатуны',
      'Crankshaft and rods',
      maxWidth: 245,
    );
    _caption(
      canvas,
      const Offset(320, 24),
      compression ? 'Объём над поршнем' : 'Ход поршней',
      compression ? 'Volume above piston' : 'Piston travel',
    );
  }

  void _liftedLoad(Canvas canvas, double p) {
    _road(canvas, 270, 106, 533);
    final y = 210 - p * 115;
    _section(
      canvas,
      Rect.fromCenter(center: Offset(320, y), width: 116, height: 76),
    );
    _caption(canvas, Offset(320, y - 12), 'Груз', 'Load');
    _arrow(canvas, Offset(236, y + 34), Offset(236, y - 62));
    _caption(canvas, const Offset(172, 169), 'Сила', 'Force');
    canvas.drawLine(const Offset(459, 210), Offset(459, y), _stroke(_blue, 2));
    for (final dy in [210.0, y]) {
      canvas.drawLine(Offset(450, dy), Offset(468, dy), _stroke(_blue, 2));
    }
    _caption(canvas, const Offset(495, 249), 'Подъём', 'Lift');
  }

  void _rollAssembly(Canvas canvas, double p) {
    final roll = .19 * p;
    const pivot = Offset(320, 174);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(roll);
    final shell = Path()
      ..moveTo(-209, 35)
      ..quadraticBezierTo(-219, 2, -164, -17)
      ..lineTo(-105, -24)
      ..quadraticBezierTo(-77, -75, 0, -78)
      ..quadraticBezierTo(77, -75, 105, -24)
      ..lineTo(164, -17)
      ..quadraticBezierTo(219, 2, 209, 35)
      ..close();
    _steel(canvas, shell, const Rect.fromLTWH(-217, -78, 434, 113));
    canvas.drawLine(
      const Offset(-100, -18),
      const Offset(100, -18),
      _stroke(_blue, 4),
    );
    canvas.restore();
    for (final side in [-1.0, 1.0]) {
      final x = 320 + side * 156;
      final tilt = -side * .16 + roll;
      final y = 273 - ApexFigureGeometry.tireSupport(tilt, 20, 43, 6);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tilt);
      _section(canvas, const Rect.fromLTWH(-20, -43, 40, 86));
      canvas.restore();
      canvas.drawLine(
        Offset(x, 161),
        Offset(x, 273),
        _stroke(_accent.withValues(alpha: .65), 1.6),
      );
    }
    _road(canvas, 273, 93, 547);
    _caption(
      canvas,
      const Offset(320, 295),
      'Развал относительно дороги',
      'Camber relative to road',
    );
  }
}
