import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/weapon_config.dart';
import '../../knight_game.dart';
import '../../rendering/weapon_painter.dart';

/// Axe skill: copies of the weapon whirl around the knight, shredding
/// everything in range. Higher tiers get more blades.
class OrbitBlades extends PositionComponent with HasGameReference<KnightGame> {
  OrbitBlades({required this.weapon}) : super(priority: 100000);

  static const double duration = 1.7;
  static const double tick = 0.2;
  static const double radius = 105;
  final WeaponDef weapon;
  double _t = 0, _tick = 0;
  final WeaponPainter _painter = WeaponPainter();
  final Paint _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  int get _count => weapon.rarity.index >= 4 ? 5 : 3;

  @override
  void update(double dt) {
    final pl = game.player;
    _t += dt;
    if (_t >= duration || pl.isDead) {
      removeFromParent();
      return;
    }
    position.setValues(pl.x, pl.y - 28);
    _tick += dt;
    if (_tick < tick) return;
    _tick = 0;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (!e.alive) continue;
      final dx = e.x - pl.x, dy = e.y - pl.y;
      final r = radius + 40 + e.radius;
      if (dx * dx + dy * dy > r * r) continue;
      game.skills.strike(e, 0.8, math.atan2(dy, dx), fx: false);
    }
  }

  @override
  void render(Canvas canvas) {
    final inOut = math.min(1.0, math.min(_t / 0.2, (duration - _t) / 0.25));
    final r = radius * (0.4 + 0.6 * inOut);
    final c = weapon.fxColor;
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    final n = _count;
    for (var i = 0; i < n; i++) {
      final a = _t * 9 + i * math.pi * 2 / n;
      // Motion trail behind each blade.
      _p
        ..strokeWidth = 20
        ..color = c.withValues(alpha: 0.18 * inOut);
      canvas.drawArc(rect, a - 1.0, 1.0, false, _p);
      _p
        ..strokeWidth = 6
        ..color = c.withValues(alpha: 0.75 * inOut);
      canvas.drawArc(rect, a - 0.7, 0.7, false, _p);
      canvas.save();
      canvas.translate(math.cos(a) * r, math.sin(a) * r);
      canvas.rotate(_t * 26 + i);
      canvas.scale(1.15);
      canvas.translate(-weapon.type.length / 2, 0);
      _painter.paint(canvas, weapon, _t);
      canvas.restore();
    }
  }
}
