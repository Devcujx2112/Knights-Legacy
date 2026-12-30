import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/enemy_config.dart';
import '../../knight_game.dart';

/// Projectile fired by a ranged enemy. Flies straight; dodge it or dash.
class EnemyShot extends PositionComponent with HasGameReference<KnightGame> {
  EnemyShot(
      {required Vector2 at,
      required Vector2 target,
      required this.kind,
      required this.damage})
      : super(position: at.clone(), priority: 90000) {
    final a = math.atan2(target.y - at.y, target.x - at.x);
    final v = speedOf(kind);
    _vel = Vector2(math.cos(a) * v, math.sin(a) * v);
    angle = a;
  }

  final ShotKind kind;
  final double damage;
  late final Vector2 _vel;
  double _t = 0;
  final Paint _p = Paint();

  static double speedOf(ShotKind k) => switch (k) {
        ShotKind.arrow => 250,
        ShotKind.venom => 170,
        ShotKind.shadow => 140,
        ShotKind.fire => 200,
        ShotKind.ice => 180,
        ShotKind.sand => 230,
        ShotKind.light => 260,
      };

  static Color colorOf(ShotKind k) => switch (k) {
        ShotKind.arrow => const Color(0xFFFFD9A0),
        ShotKind.venom => const Color(0xFF7CFF6B),
        ShotKind.shadow => const Color(0xFFC79BFF),
        ShotKind.fire => const Color(0xFFFF8A2E),
        ShotKind.ice => const Color(0xFF9BEBFF),
        ShotKind.sand => const Color(0xFFE8C070),
        ShotKind.light => const Color(0xFFFFF2A0),
      };

  @override
  void update(double dt) {
    _t += dt;
    position.addScaled(_vel, dt);
    final p = game.player;
    final dx = p.x - x, dy = p.y - 24 - y;
    final r = p.radius + 4;
    if (!p.isDead && dx * dx + dy * dy < r * r) {
      p.takeDamage(damage);
      removeFromParent();
    } else if (_t > 2.2) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final c = colorOf(kind);
    if (kind == ShotKind.arrow) {
      _p
        ..color = const Color(0xFF17111F)
        ..strokeWidth = 4;
      canvas.drawLine(const Offset(-14, 0), const Offset(6, 0), _p);
      _p
        ..color = c
        ..strokeWidth = 2;
      canvas.drawLine(const Offset(-14, 0), const Offset(6, 0), _p);
      canvas.drawCircle(const Offset(8, 0), 3, _p);
      _p.color = const Color(0xFFE5484D);
      canvas.drawCircle(const Offset(-14, 0), 2.6, _p);
      return;
    }
    // Glowing orb with a short tail.
    final pulse = math.sin(_t * 18);
    for (var i = 3; i >= 1; i--) {
      _p.color = c.withValues(alpha: 0.16 * (4 - i));
      canvas.drawCircle(Offset(-i * 6.0, 0), 7.0 - i, _p);
    }
    _p.color = c.withValues(alpha: 0.35);
    canvas.drawCircle(Offset.zero, 9 + pulse, _p);
    _p.color = c;
    canvas.drawCircle(Offset.zero, 5.5, _p);
    _p.color = const Color(0xFFFFFFFF);
    canvas.drawCircle(const Offset(1, -1), 2.2, _p);
  }
}
