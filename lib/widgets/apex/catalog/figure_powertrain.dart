part of 'figure_painter.dart';

extension _FigurePowertrain on ApexCatalogPainter {
  static const _ink = ApexCatalogPainter._ink;
  static const _blue = ApexCatalogPainter._blue;
  static const _accent = ApexCatalogPainter._accent;
  static const _muted = ApexCatalogPainter._muted;
  static const _metal = Color(0xFFAEC5CF);

  void _boostAssembly(Canvas canvas, ApexFigureMotion motion, double angle) {
    final turbo = motion == ApexFigureMotion.turbo;
    final blower = motion == ApexFigureMotion.supercharger;
    const left = Offset(193, 168);
    const right = Offset(447, 168);
    if (blower) {
      const lobes = [Offset(278, 164), Offset(362, 164)];
      _section(canvas, const Rect.fromLTWH(214, 83, 212, 162));
      _box(canvas, const Rect.fromLTWH(228, 105, 184, 117), fill: Colors.white);
      for (var i = 0; i < lobes.length; i++) {
        final at = lobes[i];
        final direction = i == 0 ? angle : -angle + math.pi / 2;
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(direction);
        final rotor = Path()
          ..moveTo(0, -9)
          ..cubicTo(11, -9, 14, -19, 25, -18)
          ..cubicTo(41, -17, 41, 17, 25, 18)
          ..cubicTo(14, 19, 11, 9, 0, 9)
          ..cubicTo(-11, 9, -14, 19, -25, 18)
          ..cubicTo(-41, 17, -41, -17, -25, -18)
          ..cubicTo(-14, -19, -11, -9, 0, -9)
          ..close();
        canvas.drawPath(rotor, Paint()..color = _blue);
        _bearing(canvas, Offset.zero, 9);
        canvas.restore();
      }
      _arrow(canvas, const Offset(168, 165), const Offset(220, 165));
      _arrow(canvas, const Offset(420, 165), const Offset(472, 165));
      _caption(
        canvas,
        const Offset(320, 260),
        'Два встречных ротора',
        'Counter-rotating rotors',
      );
      _caption(canvas, const Offset(132, 194), 'Вход', 'Intake');
      _caption(canvas, const Offset(501, 194), 'Выход', 'Discharge');
      return;
    }
    if (turbo) {
      _section(canvas, const Rect.fromLTWH(193, 156, 254, 24));
      _impeller(canvas, left, 68, angle, _accent);
      _impeller(canvas, right, 68, angle, _blue);
      _caption(canvas, const Offset(193, 259), 'Турбина', 'Turbine');
      _caption(canvas, const Offset(447, 259), 'Компрессор', 'Compressor');
      _caption(canvas, const Offset(320, 112), 'Общий вал', 'Shared shaft');
      _caption(canvas, const Offset(193, 43), 'Выхлоп', 'Exhaust');
      _caption(canvas, const Offset(447, 43), 'Свежий воздух', 'Intake air');
    } else {
      _impeller(canvas, const Offset(320, 160), 90, angle, _blue);
      _arrow(canvas, const Offset(219, 159), const Offset(269, 159));
      _arrow(canvas, const Offset(387, 94), const Offset(430, 63));
      _caption(
        canvas,
        const Offset(320, 275),
        'Крыльчатка компрессора',
        'Compressor impeller',
      );
      _caption(canvas, const Offset(459, 44), 'Выход', 'Discharge');
    }
  }

  void _impeller(
    Canvas canvas,
    Offset centre,
    double radius,
    double angle,
    Color color,
  ) {
    final housing = Rect.fromCircle(center: centre, radius: radius);
    final shape = Path()..addOval(housing);
    _steel(canvas, shape, housing);
    _hatch(canvas, shape, housing);
    canvas.drawCircle(centre, radius - 11, Paint()..color = Colors.white);
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(angle);
    for (var blade = 0; blade < 10; blade++) {
      final path = Path()
        ..moveTo(radius * .19, 0)
        ..quadraticBezierTo(
          radius * .51,
          -radius * .28,
          radius * .80,
          -radius * .14,
        );
      canvas.drawPath(path, _stroke(color, blade == 0 ? 6 : 3.6));
      canvas.rotate(math.pi / 5);
    }
    _bearing(canvas, Offset.zero, radius * .17);
    canvas.restore();
  }

  void _hybridAssembly(Canvas canvas, ApexFigureMotion motion, double angle) {
    const battery = Offset(460, 69);
    const engine = Offset(112, 159);
    const generator = Offset(261, 70);
    const joint = Offset(277, 165);
    const motor = Offset(418, 162);
    const axle = Offset(532, 230);
    final electric = motion == ApexFigureMotion.hybridElectric;
    final regen = motion == ApexFigureMotion.hybridRegen;
    final charge = motion == ApexFigureMotion.hybridCharge;
    final cruise = motion == ApexFigureMotion.hybridCruise;
    final series = motion == ApexFigureMotion.hybridSeries;
    final parallel = motion == ApexFigureMotion.hybridParallel;
    final powerSplit =
        motion == ApexFigureMotion.hybridOverview ||
        motion == ApexFigureMotion.hybridSplit;
    final tractionAssist = motion == ApexFigureMotion.hybridBoost || parallel;
    final engineOn = !electric && !regen;
    final motorOn = electric || regen || tractionAssist || series || powerSplit;
    final generatorOn =
        engineOn && !parallel && (series || charge || cruise || powerSplit);
    final engineToWheels = engineOn && !series && !charge;
    final wheelsOn = !charge;

    if (series) {
      _shaft(canvas, engine, generator, angle, engineOn);
    } else {
      _shaft(canvas, engine, joint, angle, engineOn);
      if (!parallel && !electric && !regen) {
        _shaft(canvas, joint, generator, angle, generatorOn);
      }
      _shaft(canvas, joint, motor, angle, engineToWheels);
    }
    _shaft(canvas, motor, axle, angle, wheelsOn, reverseFlow: regen);
    if (motorOn || generatorOn) {
      const bus = Offset(418, 105);
      final motorLead = Path()
        ..moveTo(bus.dx, bus.dy)
        ..lineTo(motor.dx, motor.dy);
      final batteryLead = Path()
        ..moveTo(battery.dx, battery.dy)
        ..lineTo(battery.dx, bus.dy)
        ..lineTo(bus.dx, bus.dy);
      final generatorLead = Path()
        ..moveTo(generator.dx, generator.dy)
        ..lineTo(generator.dx + 44, bus.dy)
        ..lineTo(bus.dx, bus.dy);
      if (motorOn) _electricalPath(canvas, motorLead, angle, reverse: regen);
      if (generatorOn) _electricalPath(canvas, generatorLead, angle);
      if (series || powerSplit) {
        canvas.drawPath(batteryLead, _stroke(_muted, 2));
      } else {
        _electricalPath(
          canvas,
          batteryLead,
          angle,
          reverse: regen || charge || (generatorOn && !motorOn),
        );
      }
    }

    _section(canvas, Rect.fromCenter(center: battery, width: 102, height: 40));
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(415 + i * 19, 57, 13, 23),
        Paint()..color = _blue.withValues(alpha: regen || charge ? .8 : .36),
      );
    }
    _section(canvas, Rect.fromCenter(center: engine, width: 84, height: 80));
    for (var i = 0; i < 3; i++) {
      final x = engine.dx - 24 + i * 24;
      final travel = engineOn
          ? 12 * math.sin(angle + i * 2 * math.pi / 3)
          : 0.0;
      _box(
        canvas,
        Rect.fromCenter(
          center: Offset(x, engine.dy + travel),
          width: 14,
          height: 18,
        ),
      );
    }
    if (!series) _bearing(canvas, joint, 18);
    if (!parallel && !electric && !regen) {
      _impeller(canvas, generator, 25, generatorOn ? angle : 0, _blue);
    }
    _impeller(canvas, motor, 30, wheelsOn ? angle : 0, _blue);
    _hub(canvas, axle, 34, wheelsOn ? angle : 0);
    _caption(canvas, const Offset(112, 218), 'ДВС', 'Engine');
    if (!parallel && !electric && !regen) {
      _caption(canvas, const Offset(261, 31), 'Генератор', 'Generator');
    }
    _caption(canvas, const Offset(460, 29), 'Аккумулятор', 'Battery');
    _caption(canvas, const Offset(407, 203), 'Электромотор', 'Motor');
    _caption(canvas, const Offset(533, 270), 'Колёса', 'Wheels');
    canvas.drawLine(
      const Offset(64, 294),
      const Offset(93, 294),
      _stroke(_blue, 3),
    );
    _caption(
      canvas,
      const Offset(103, 284),
      'Электрическая связь',
      'Electrical path',
      align: TextAlign.left,
    );
    canvas.drawLine(
      const Offset(300, 294),
      const Offset(329, 294),
      _stroke(_ink, 4),
    );
    _caption(
      canvas,
      const Offset(339, 284),
      'Механическая связь',
      'Mechanical path',
      align: TextAlign.left,
    );
  }

  void _electricalPath(
    Canvas canvas,
    Path path,
    double angle, {
    bool reverse = false,
  }) {
    canvas.drawPath(path, _stroke(_blue, 3));
    final metric = path.computeMetrics().first;
    for (var i = 0; i < 3; i++) {
      final t = (angle / (2 * math.pi) + i / 3) % 1;
      final dot = metric.getTangentForOffset(
        metric.length * (reverse ? 1 - t : t),
      );
      if (dot != null) {
        canvas.drawCircle(dot.position, 4, Paint()..color = _blue);
      }
    }
  }

  void _shaft(
    Canvas canvas,
    Offset from,
    Offset to,
    double angle,
    bool active, {
    bool reverseFlow = false,
  }) {
    canvas.drawLine(from, to, _stroke(active ? _ink : _muted, 9));
    canvas.drawLine(from, to, _stroke(_metal, 4));
    if (!active) return;
    final vector = to - from;
    final normal = Offset(-vector.dy, vector.dx) / vector.distance;
    final point = from + vector * .5;
    final offset = normal * (3.5 * math.sin(angle));
    canvas.drawLine(
      point - vector * .23 + offset,
      point + vector * .23 + offset,
      _stroke(_accent, 2.5),
    );
    if (reverseFlow) {
      _arrow(
        canvas,
        point + vector * .17 - normal * 12,
        point - vector * .17 - normal * 12,
      );
    }
  }

  void _differentialAssembly(Canvas canvas, ApexFigureMotion motion, double p) {
    final locking = motion == ApexFigureMotion.clutchDiff;
    final angle = p * (locking ? 8 : 2) * math.pi;
    final friction =
        motion == ApexFigureMotion.clutchDiff ||
        motion == ApexFigureMotion.limitedDiff;
    final slip = switch (motion) {
      ApexFigureMotion.slippingDiff => .55,
      ApexFigureMotion.limitedDiff => .16,
      _ => .27,
    };
    const left = Offset(121, 174);
    const right = Offset(519, 174);
    const carrier = Offset(320, 174);
    final (leftAngle, rightAngle) = locking
        ? ApexFigureGeometry.clutchDifferentialAngles(p)
        : ApexFigureGeometry.differentialAngles(p, slip);
    _shaft(canvas, left, carrier, leftAngle, true);
    _shaft(canvas, carrier, right, rightAngle, true);
    _shaft(canvas, const Offset(320, 60), carrier, angle, true);
    final caseBox = Rect.fromCenter(center: carrier, width: 207, height: 119);
    _section(canvas, caseBox);
    _box(canvas, caseBox.deflate(10));
    _bearing(canvas, carrier, 29);
    for (final side in [-1.0, 1.0]) {
      final gear = Offset(320 + side * 69, 174);
      canvas.drawOval(
        Rect.fromCenter(center: gear, width: 20, height: 75),
        _stroke(_ink, 5),
      );
      final rotation = side < 0 ? leftAngle : rightAngle;
      canvas.drawCircle(
        gear.translate(0, 33 * math.cos(rotation)),
        4,
        Paint()..color = _accent,
      );
      if (friction) {
        final clamp = locking ? ApexFigureGeometry.clutchEngagement(p) : .65;
        for (var i = 0; i < 4; i++) {
          final x = 320 + side * (45 + i * (5 - 2.6 * clamp));
          _section(canvas, Rect.fromLTWH(x, 148, 2.5, 54));
        }
      }
    }
    for (final side in [-1.0, 1.0]) {
      final satellite = Offset(320, 174 + side * 39);
      _gear(canvas, satellite, 13, side * (rightAngle - leftAngle) / 2, 10);
    }
    _hub(canvas, left, 39, leftAngle);
    _hub(canvas, right, 39, rightAngle);
    _caption(canvas, const Offset(320, 26), 'Входной привод', 'Input drive');
    _caption(
      canvas,
      const Offset(320, 268),
      friction ? 'Пакеты фрикционов' : 'Полуоси и сателлиты',
      friction ? 'Clutch packs' : 'Output shafts and spider gears',
    );
  }

  void _hydraulicAssembly(Canvas canvas, double p) {
    const pivot = Offset(132, 91);
    final theta = -.22 * p;
    final pedal = pivot + Offset(-math.sin(theta), math.cos(theta)) * 110;
    final joint = pivot + Offset(-math.sin(theta), math.cos(theta)) * 52;
    final master = Rect.fromLTWH(212, 123, 153, 40);
    canvas.drawLine(pivot, pedal, _stroke(_ink, 10));
    _section(canvas, Rect.fromCenter(center: pedal, width: 45, height: 13));
    _bearing(canvas, pivot, 9);
    canvas.drawLine(joint, Offset(242 + p * 20, 143), _stroke(_ink, 8));
    _section(canvas, master);
    final bore = master.deflate(5);
    final piston = Rect.fromLTWH(238 + p * 20, 129, 13, 28);
    _box(canvas, bore, fill: Colors.white);
    canvas.drawRect(
      Rect.fromLTRB(piston.right, bore.top, bore.right, bore.bottom),
      Paint()..color = const Color(0xFFBEDCE4),
    );
    canvas.drawLine(const Offset(217, 143), piston.center, _stroke(_ink, 6));
    _section(canvas, piston);
    final line = Path()
      ..moveTo(365, 143)
      ..lineTo(420, 143)
      ..lineTo(420, 87)
      ..lineTo(502, 87)
      ..moveTo(420, 143)
      ..lineTo(420, 212)
      ..lineTo(502, 212);
    canvas.drawPath(line, _stroke(_ink, 7));
    canvas.drawPath(line, _stroke(_blue.withValues(alpha: .35 + .65 * p), 4));
    for (final y in [87.0, 212.0]) {
      _section(
        canvas,
        Rect.fromCenter(center: Offset(544, y), width: 17, height: 63),
      );
      _section(
        canvas,
        Rect.fromCenter(center: Offset(502 + p * 27, y), width: 13, height: 39),
      );
      _section(
        canvas,
        Rect.fromCenter(center: Offset(586 - p * 27, y), width: 13, height: 39),
      );
    }
    _caption(canvas, const Offset(125, 235), 'Педаль', 'Pedal');
    _caption(
      canvas,
      const Offset(286, 178),
      'Главный цилиндр',
      'Master cylinder',
    );
    _caption(canvas, const Offset(528, 263), 'Колодки', 'Pads');
  }

  void _valveAssembly(Canvas canvas, double angle) {
    const center = Offset(320, 254);
    final pistonY = 199 - 19 * math.cos(angle * 2);
    _section(canvas, const Rect.fromLTWH(249, 133, 14, 111));
    _section(canvas, const Rect.fromLTWH(377, 133, 14, 111));
    _section(
      canvas,
      Rect.fromCenter(center: Offset(320, pistonY), width: 108, height: 30),
    );
    _bearing(canvas, center, 18);
    canvas.drawLine(Offset(320, pistonY + 10), center, _stroke(_ink, 8));
    for (final side in [-1.0, 1.0]) {
      final x = 320 + side * 38;
      final port = Path()
        ..moveTo(320 + side * 178, 93)
        ..quadraticBezierTo(x + side * 28, 92, x, 138);
      canvas.drawPath(port, _stroke(_muted, 21));
      canvas.drawPath(port, _stroke(Colors.white, 14));
      final cam = side < 0 ? angle : angle + math.pi * .5;
      final fraction = angle / (2 * math.pi);
      final lift = ApexFigureGeometry.valveLift(fraction, intake: side < 0);
      _gear(canvas, Offset(x, 56), 22, cam, 12);
      canvas.drawLine(
        Offset(x, 81 + lift),
        Offset(x, 132 + lift),
        _stroke(_ink, 6),
      );
      canvas.drawLine(
        Offset(x - 12, 132 + lift),
        Offset(x + 12, 132 + lift),
        _stroke(_blue, 7),
      );
      if (lift > 3) {
        final metric = port.computeMetrics().first;
        final stroke = side < 0 ? fraction * 4 : (fraction - .75) * 4;
        final dot = metric.getTangentForOffset(
          metric.length * (side < 0 ? stroke : 1 - stroke),
        );
        if (dot != null) {
          canvas.drawCircle(dot.position, 4, Paint()..color = _accent);
        }
      }
    }
    _caption(canvas, const Offset(141, 133), 'Впуск', 'Intake');
    _caption(canvas, const Offset(501, 133), 'Выпуск', 'Exhaust');
    _caption(
      canvas,
      const Offset(320, 286),
      'Клапаны и поршень',
      'Valves and piston',
    );
  }
}
