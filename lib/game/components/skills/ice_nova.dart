import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import 'skill_fx.dart';

/// Frost Hammer skill: three rings of giant ice crystals erupt outward and
/// freeze everything they catch.
class IceNova extends PositionComponent with HasGameReference<KnightGame> {
  IceNova({required Vector2 at}) : super(position: at.clone(), priority: 100000);

  static const List<double> radii = [85, 160, 235];
  static const List<int> counts = [8, 13, 18];
  static const double stagger = 0.14;
  static const double life = 2.0;
  double _t = 0;
  final List<bool> _done = [false, false, false];
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    for (var k = 0; k < 3; k++) {
      if (_done[k] || _t < k * stagger) continue;
      _done[k] = true;
      game.skills.hitArea(x, y, radii[k] + 34, k == 0 ? 3.0 : 1.5,
          stun: 3.5, fx: false, inner: k == 0 ? 0 : radii[k - 1] + 34);
      game.shake(8);
    }
  }

  @override
  void render(Canvas canvas) {
    final fade = _t < 1.5 ? 1.0 : (1 - (_t - 1.5) / 0.5).clamp(0.0, 1.0);
    SkillFx.magicCircle(canvas, Offset.zero, 245, _t, const Color(0xFF9FE8FF),
        0.7 * fade);
    // Expanding frost mist.
    final mist = (_t / 0.5).clamp(0.0, 1.0);
    _f.color = Color.fromRGBO(200, 240, 255, 0.16 * fade);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset.zero, width: 520 * mist, height: 310 * mist),
        _f);
    for (var k = 0; k < 3; k++) {
      final lt = _t - k * stagger;
      if (lt <= 0) continue;
      final grow = (lt / 0.16).clamp(0.0, 1.0);
      final n = counts[k];
      // Back half first so nearer crystals overlap farther ones.
      for (var pass = 0; pass < 2; pass++) {
        for (var i = 0; i < n; i++) {
          final ang = i * math.pi * 2 / n + k * 0.3;
          final sy = math.sin(ang);
          if ((sy < 0) != (pass == 0)) continue;
          final o = Offset(math.cos(ang) * radii[k], sy * radii[k] * 0.6);
          final h = (46 + (i * 37 % 5) * 9 + k * 10) * grow;
          final w = 11.0 + (i % 3) * 3;
          final lean = math.cos(ang) * 10;
          _path
            ..reset()
            ..moveTo(o.dx - w, o.dy)
            ..lineTo(o.dx + lean, o.dy - h)
            ..lineTo(o.dx + w, o.dy)
            ..close();
          _f.color = const Color(0xFF6FC8EE).withValues(alpha: 0.92 * fade);
          canvas.drawPath(_path, _f);
          _path
            ..reset()
            ..moveTo(o.dx - w * 0.15, o.dy)
            ..lineTo(o.dx + lean, o.dy - h)
            ..lineTo(o.dx + w, o.dy)
            ..close();
          _f.color = const Color(0xFFE4F8FF).withValues(alpha: 0.95 * fade);
          canvas.drawPath(_path, _f);
          _l
            ..strokeWidth = 1.2
            ..color = const Color(0xFFFFFFFF).withValues(alpha: fade);
          canvas.drawLine(Offset(o.dx - w * 0.5, o.dy - h * 0.3),
              Offset(o.dx + lean * 0.8, o.dy - h * 0.92), _l);
        }
      }
    }
    // Snowflakes drifting up.
    for (var i = 0; i < 22; i++) {
      final f = (_t * 0.6 + SkillFx.noise(3, i)) % 1;
      final ang = SkillFx.noise(7, i) * math.pi * 2;
      final d = 40 + SkillFx.noise(11, i) * 210;
      final o = Offset(math.cos(ang) * d, math.sin(ang) * d * 0.6 - f * 90);
      _l
        ..strokeWidth = 1.4
        ..color = const Color(0xFFFFFFFF)
            .withValues(alpha: math.sin(f * math.pi) * fade);
      canvas.drawLine(o.translate(-4, 0), o.translate(4, 0), _l);
      canvas.drawLine(o.translate(0, -4), o.translate(0, 4), _l);
      canvas.drawLine(o.translate(-3, -3), o.translate(3, 3), _l);
      canvas.drawLine(o.translate(-3, 3), o.translate(3, -3), _l);
    }
  }
}
