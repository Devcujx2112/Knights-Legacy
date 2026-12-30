import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../effects/hit_burst.dart';
import '../enemies/enemy.dart';

/// Arrow or bolt fired by the knight. Passes through [pierce] enemies.
class PlayerArrow extends PositionComponent with HasGameReference<KnightGame> {
  PlayerArrow({
    required Vector2 at,
    required double angle,
    required this.damage,
    required this.crit,
    required this.pierce,
    required this.color,
    this.heavy = false,
    this.scale2 = 1,
    this.rage = false,
  }) : super(position: at.clone(), angle: angle, priority: 90000);

  final double damage;
  final bool crit;
  int pierce;
  final Color color;
  final bool heavy;
  final double scale2;

  /// Normal shots build rage; skill projectiles do not.
  final bool rage;
  double _t = 0;
  final Set<Enemy> _hit = {};
  final Paint _p = Paint()..strokeCap = StrokeCap.round;
  final Path _path = Path();

  @override
  void update(double dt) {
    _t += dt;
    if (_t > 0.6) {
      removeFromParent();
      return;
    }
    final v = (heavy ? 640.0 : 560.0) * dt;
    x += math.cos(angle) * v;
    y += math.sin(angle) * v;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0 && pierce > 0; i--) {
      if (i >= list.length) continue;
      final e = list[i];
      if (!e.alive || _hit.contains(e)) continue;
      // Arrows fly at chest height.
      final dx = e.x - x, dy = e.y - 24 * e.config.style.scale - y;
      final r = e.radius + 6 * scale2;
      if (dx * dx + dy * dy > r * r) continue;
      _hit.add(e);
      pierce--;
      game.world.add(HitBurst(
          at: e.position + Vector2(0, -e.config.style.height * 0.5),
          color: color,
          big: crit));
      e.takeDamage(damage, crit: crit, fromAngle: angle);
      game.skills.onWeaponHit(e, damage);
      if (rage) game.skills.addRage(1);
    }
    if (pierce <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    canvas.scale(scale2);
    final len = heavy ? 24.0 : 20.0;
    _p
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = heavy ? 8 : 5;
    canvas.drawLine(Offset(-len - 16, 0), const Offset(0, 0), _p);
    _p
      ..color = const Color(0xFF17111F)
      ..strokeWidth = heavy ? 5 : 3.6;
    canvas.drawLine(Offset(-len, 0), const Offset(2, 0), _p);
    _p
      ..color = color
      ..strokeWidth = heavy ? 3 : 1.8;
    canvas.drawLine(Offset(-len, 0), const Offset(2, 0), _p);
    _path
      ..reset()
      ..moveTo(0, -4.5)
      ..lineTo(9, 0)
      ..lineTo(0, 4.5)
      ..close();
    canvas.drawPath(_path, _p);
    canvas.drawLine(Offset(-len, 0), Offset(-len - 4, -4), _p);
    canvas.drawLine(Offset(-len, 0), Offset(-len - 4, 4), _p);
  }
}
