import 'dart:math' as math;
import 'dart:ui';

/// Shared drawing helpers for skills.
class SkillFx {
  static final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final Path _path = Path();

  static double noise(double seed, int i) {
    final v = math.sin(seed + i * 12.9898) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// Rotating rune circle lying on the ground (flattened for the tilt).
  static void magicCircle(
      Canvas c, Offset at, double r, double t, Color color, double alpha) {
    if (alpha <= 0) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(1, 0.6);
    _l
      ..strokeWidth = 14
      ..color = color.withValues(alpha: 0.18 * alpha);
    c.drawCircle(Offset.zero, r, _l);
    _l
      ..strokeWidth = 3
      ..color = color.withValues(alpha: alpha);
    c.drawCircle(Offset.zero, r, _l);
    c.drawCircle(Offset.zero, r * 0.86, _l);
    _l.strokeWidth = 2;
    c.drawCircle(Offset.zero, r * 0.45, _l);
    // Two counter-rotating triangles form a hexagram.
    for (var k = 0; k < 2; k++) {
      final rot = (k == 0 ? t : -t) * 0.8 + k * math.pi;
      _path.reset();
      for (var i = 0; i < 3; i++) {
        final a = rot + i * math.pi * 2 / 3;
        final o = Offset(math.cos(a) * r * 0.86, math.sin(a) * r * 0.86);
        i == 0 ? _path.moveTo(o.dx, o.dy) : _path.lineTo(o.dx, o.dy);
      }
      _path.close();
      c.drawPath(_path, _l);
    }
    // Rune ticks between the two outer rings.
    for (var i = 0; i < 24; i++) {
      final a = t * 0.5 + i * math.pi / 12;
      c.drawLine(Offset(math.cos(a) * r * 0.89, math.sin(a) * r * 0.89),
          Offset(math.cos(a) * r * 0.97, math.sin(a) * r * 0.97), _l);
    }
    c.restore();
  }
}
