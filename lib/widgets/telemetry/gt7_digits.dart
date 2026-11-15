import 'package:flutter/material.dart';

/// Scalable squared instrument digits traced as strokes, with a spoken value.
/// The game font is not bundled; these paths reproduce its shallow proportions and
/// chamfered strokes without embedding a screenshot or private font.
class Gt7Digits extends StatelessWidget {
  const Gt7Digits(
    this.value, {
    super.key,
    this.height = 40,
    this.color = const Color(0xFFF1F2EE),
  });
  static final _supported = RegExp(r"^[0-9.:′' /—+\-]+$");

  final String value;
  final double height;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.textScalerOf(context).scale(height);
    if (!_supported.hasMatch(value)) {
      return Text(
        value,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontSize: height, color: color),
      );
    }
    final units = value
        .split('')
        .fold<double>(
          0,
          (n, c) => n + (_DigitPainter.paths.containsKey(c) ? 45 : 15),
        );
    return Semantics(
      label: value,
      child: SizedBox(
        width: units * h * _DigitPainter.aspect / 58,
        height: h,
        child: CustomPaint(painter: _DigitPainter(value, color)),
      ),
    );
  }
}

class _DigitPainter extends CustomPainter {
  _DigitPainter(this.value, this.color);
  final String value;
  final Color color;
  static const aspect = 1.72;

  // Separate point lists form individual strokes.
  static const paths = <String, List<List<Offset>>>{
    '0': [
      [
        Offset(7, 4),
        Offset(30, 4),
        Offset(33, 7),
        Offset(33, 50),
        Offset(30, 53),
        Offset(7, 53),
        Offset(4, 50),
        Offset(4, 7),
        Offset(7, 4),
      ],
    ],
    '1': [
      [Offset(12, 4), Offset(16, 4), Offset(20, 8), Offset(20, 53)],
    ],
    '2': [
      [
        Offset(4, 10),
        Offset(4, 7),
        Offset(7, 4),
        Offset(30, 4),
        Offset(33, 7),
        Offset(33, 19),
        Offset(30, 24),
        Offset(7, 33),
        Offset(4, 38),
        Offset(4, 53),
        Offset(33, 53),
      ],
    ],
    '3': [
      [
        Offset(4, 4),
        Offset(30, 4),
        Offset(33, 7),
        Offset(33, 50),
        Offset(30, 53),
        Offset(4, 53),
      ],
      [Offset(10, 27), Offset(33, 27)],
    ],
    '4': [
      [Offset(18, 4), Offset(4, 30), Offset(5, 33), Offset(33, 33)],
      [Offset(33, 4), Offset(33, 53)],
    ],
    '5': [
      [
        Offset(33, 4),
        Offset(4, 4),
        Offset(4, 27),
        Offset(30, 27),
        Offset(33, 30),
        Offset(33, 50),
        Offset(30, 53),
        Offset(4, 53),
      ],
    ],
    '6': [
      [
        Offset(33, 4),
        Offset(7, 4),
        Offset(4, 7),
        Offset(4, 50),
        Offset(7, 53),
        Offset(30, 53),
        Offset(33, 50),
        Offset(33, 30),
        Offset(30, 27),
        Offset(4, 27),
      ],
    ],
    '7': [
      [Offset(4, 4), Offset(33, 4), Offset(33, 53)],
    ],
    '8': [
      [
        Offset(7, 4),
        Offset(30, 4),
        Offset(33, 7),
        Offset(33, 50),
        Offset(30, 53),
        Offset(7, 53),
        Offset(4, 50),
        Offset(4, 7),
        Offset(7, 4),
      ],
      [Offset(4, 27), Offset(33, 27)],
    ],
    '9': [
      [
        Offset(4, 53),
        Offset(30, 53),
        Offset(33, 50),
        Offset(33, 7),
        Offset(30, 4),
        Offset(7, 4),
        Offset(4, 7),
        Offset(4, 24),
        Offset(7, 27),
        Offset(33, 27),
      ],
    ],
  };
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final scale = size.height / 58;
    canvas.scale(scale * aspect, scale);
    final ink = Paint()
      ..color = color
      ..strokeWidth = 5.4
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    double x = 2;
    for (final c in value.split('')) {
      final glyph = paths[c];
      if (glyph != null) {
        for (final stroke in glyph) {
          final path = Path()..moveTo(x + stroke.first.dx, stroke.first.dy);
          for (final p in stroke.skip(1)) {
            path.lineTo(x + p.dx, p.dy);
          }
          canvas.drawPath(path, ink);
        }
        x += 45;
      } else {
        if (c == '.' || c == ':') {
          canvas.drawCircle(Offset(x + 4, 51), 1.8, Paint()..color = color);
        }
        if (c == ':') {
          canvas.drawCircle(Offset(x + 4, 20), 1.8, Paint()..color = color);
        }
        if (c == '-' || c == '—' || c == '+') {
          canvas.drawLine(Offset(x, 28), Offset(x + 11, 28), ink);
        }
        if (c == '+') {
          canvas.drawLine(Offset(x + 5.5, 22), Offset(x + 5.5, 34), ink);
        }
        if (c == "'" || c == '′') {
          canvas.drawLine(Offset(x + 6, 4), Offset(x + 3, 13), ink);
        }
        if (c == '/') {
          canvas.drawLine(Offset(x + 12, 4), Offset(x, 53), ink);
        }
        x += 15;
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DigitPainter old) =>
      value != old.value || color != old.color;
}
