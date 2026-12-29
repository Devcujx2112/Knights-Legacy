import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../enemies/enemy.dart';

/// Sword skill: a crescent energy wave that flies forward and pierces.
class WaveProjectile extends PositionComponent
    with HasGameReference<KnightGame> {
  WaveProjectile({required Vector2 at, required double angle, required this.color})
      : _angle = angle,
        _vx = math.cos(angle) * speed,
        _vy = math.sin(angle) * speed,
        super(position: at + Vector2(0, -28), priority: 100000);

  static const double speed = 560;
  static const double life = 0.75;
  static const double hitRadius = 62;
  final Color color;
  final double _angle, _vx, _vy;
  double _t = 0;
  final Set<Enemy> _hit = {};
  final Paint _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    x += _vx * dt;
    y += _vy * dt;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (!e.alive || _hit.contains(e)) continue;
      final dx = e.x - x, dy = e.y - 28 - y;
      final r = hitRadius + e.radius;
      if (dx * dx + dy * dy > r * r) continue;
      _hit.add(e);
      game.skills.strike(e, 3.2, _angle);
    }
  }

  @override
  void render(Canvas canvas) {
    final a = (1 - _t / life).clamp(0.0, 1.0);
    final grow = 1 + _t * 0.6;
    canvas.rotate(_angle);
    final rect = Rect.fromCircle(
        center: Offset(-46 * grow, 0), radius: 70 * grow);
    const sweep = 1.5;
    for (var i = 0; i < 3; i++) {
      // Trailing echoes behind the main crescent.
      final r = rect.shift(Offset(-i * 16.0, 0));
      _p
        ..strokeWidth = 26.0 - i * 7
        ..color = color.withValues(alpha: (0.28 - i * 0.08) * a);
      canvas.drawArc(r, -sweep / 2, sweep, false, _p);
    }
    _p
      ..strokeWidth = 11
      ..color = color.withValues(alpha: a);
    canvas.drawArc(rect, -sweep / 2, sweep, false, _p);
    _p
      ..strokeWidth = 4
      ..color = const Color(0xFFFFFFFF).withValues(alpha: a);
    canvas.drawArc(rect, -sweep / 2 + 0.1, sweep - 0.2, false, _p);
    // Sparks shed behind the wave.
    for (var i = 0; i < 10; i++) {
      final f = ((_t * 3 + i * 0.137) % 1);
      final sy = math.sin(i * 4.1) * 58 * grow;
      _p
        ..strokeWidth = 3 * (1 - f) + 0.5
        ..color = (i.isEven ? color : const Color(0xFFFFFFFF))
            .withValues(alpha: (1 - f) * a);
      final sx = 14 - f * 110;
      canvas.drawLine(Offset(sx, sy), Offset(sx - 8, sy), _p);
    }
  }
}
