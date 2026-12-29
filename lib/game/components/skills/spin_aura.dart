import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';

/// Saber skill: the knight spins for a while, slashing everything nearby.
class SpinAura extends PositionComponent with HasGameReference<KnightGame> {
  SpinAura({required this.color}) : super(priority: 100000);

  static const double duration = 1.8;
  static const double tick = 0.15;
  static const double radius = 115;
  final Color color;
  double _t = 0, _tick = 0;
  final Paint _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    final pl = game.player;
    _t += dt;
    if (_t >= duration || pl.isDead) {
      removeFromParent();
      return;
    }
    position.setValues(pl.x, pl.y - 28);
    pl.swingToward(_t * 22);
    _tick += dt;
    if (_tick < tick) return;
    _tick = 0;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (!e.alive) continue;
      final dx = e.x - pl.x, dy = e.y - pl.y;
      final r = radius + e.radius;
      if (dx * dx + dy * dy > r * r) continue;
      game.skills.strike(e, 0.7, math.atan2(dy, dx));
    }
  }

  @override
  void render(Canvas canvas) {
    final fade = math.min(1.0, (duration - _t) / 0.3);
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final inner = Rect.fromCircle(center: Offset.zero, radius: radius * 0.62);
    for (var i = 0; i < 3; i++) {
      final a0 = _t * 20 + i * math.pi * 2 / 3;
      _p
        ..strokeWidth = 22
        ..color = color.withValues(alpha: 0.22 * fade);
      canvas.drawArc(rect, a0, 1.5, false, _p);
      _p
        ..strokeWidth = 8
        ..color = color.withValues(alpha: 0.95 * fade);
      canvas.drawArc(rect, a0 + 0.3, 1.2, false, _p);
      _p
        ..strokeWidth = 3
        ..color = const Color(0xFFFFFFFF).withValues(alpha: fade);
      canvas.drawArc(rect, a0 + 0.9, 0.6, false, _p);
      _p
        ..strokeWidth = 5
        ..color = color.withValues(alpha: 0.6 * fade);
      canvas.drawArc(inner, -a0 * 1.3, 1.1, false, _p);
    }
  }
}
