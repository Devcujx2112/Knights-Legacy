import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Greatsword skill aftermath: a glowing crack tears along the ground and
/// pillars of energy erupt from it one after another.
class Fissure extends PositionComponent {
  Fissure({
    required Vector2 at,
    required double angle,
    required this.length,
    required this.color,
  })  : _cx = math.cos(angle),
        _sy = math.sin(angle),
        super(position: at.clone(), priority: 100000);

  static const double life = 1.1;
  static const int _n = 9;
  final double length;
  final Color color;
  final double _cx, _sy;
  double _t = 0;
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) removeFromParent();
  }

  Offset _pt(int i) {
    final d = length * i / _n;
    final j = i == 0 ? 0.0 : math.sin(i * 5.7) * 12;
    return Offset(_cx * d - _sy * j, _sy * d + _cx * j);
  }

  @override
  void render(Canvas canvas) {
    final fade = _t < 0.7 ? 1.0 : (1 - (_t - 0.7) / 0.4).clamp(0.0, 1.0);
    final reach = (_t / 0.18).clamp(0.0, 1.0);
    final last = (reach * _n).floor().clamp(1, _n);
    _path.reset();
    _path.moveTo(0, 0);
    for (var i = 1; i <= last; i++) {
      final o = _pt(i);
      _path.lineTo(o.dx, o.dy);
    }
    _l
      ..strokeWidth = 20
      ..color = color.withValues(alpha: 0.22 * fade);
    canvas.drawPath(_path, _l);
    _l
      ..strokeWidth = 9
      ..color = const Color(0xFF14100C).withValues(alpha: 0.9 * fade);
    canvas.drawPath(_path, _l);
    _l
      ..strokeWidth = 3
      ..color = color.withValues(alpha: fade);
    canvas.drawPath(_path, _l);

    // Erupting pillars, staggered along the crack.
    for (var i = 1; i <= _n; i++) {
      final lt = (_t - 0.05 - i * 0.035) / 0.55;
      if (lt <= 0 || lt >= 1) continue;
      final o = _pt(i);
      final h = (60 + (i.isEven ? 40 : 15)) * math.sin(lt * math.pi);
      final w = 13.0 - lt * 5;
      final a = (1 - lt).clamp(0.0, 1.0);
      _path
        ..reset()
        ..moveTo(o.dx - w, o.dy)
        ..quadraticBezierTo(o.dx - w * 0.5, o.dy - h * 0.6, o.dx, o.dy - h)
        ..quadraticBezierTo(o.dx + w * 0.5, o.dy - h * 0.6, o.dx + w, o.dy)
        ..close();
      _f.color = color.withValues(alpha: 0.85 * a);
      canvas.drawPath(_path, _f);
      _path
        ..reset()
        ..moveTo(o.dx - w * 0.4, o.dy)
        ..lineTo(o.dx, o.dy - h * 0.8)
        ..lineTo(o.dx + w * 0.4, o.dy)
        ..close();
      _f.color = const Color(0xFFFFFFFF).withValues(alpha: a);
      canvas.drawPath(_path, _f);
    }
  }
}
