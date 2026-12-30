import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/weapon_config.dart';
import '../../knight_game.dart';
import 'element_strike.dart';

/// Thunder Axe skill: the sky darkens and bolts hammer random enemies.
class Thunderstorm extends PositionComponent with HasGameReference<KnightGame> {
  Thunderstorm() : super(priority: 99999);

  static const double duration = 2.6;
  static const double interval = 0.14;
  double _t = 0, _next = 0.25;
  final math.Random _rng = math.Random();
  final Paint _f = Paint();

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= duration) {
      removeFromParent();
      return;
    }
    if (_t < _next || _t > duration - 0.3) return;
    _next = _t + interval;
    final view = game.camera.visibleWorldRect;
    final alive = [
      for (final e in game.pool.active)
        if (e.alive && view.contains(Offset(e.x, e.y))) e
    ];
    if (alive.isNotEmpty) {
      final e = alive[_rng.nextInt(alive.length)];
      game.skills.strike(e, 1.8, _rng.nextDouble() * 6.28);
    } else {
      // Nothing to hit: the storm still rages on the ground.
      game.world.add(ElementStrike(
          at: Vector2(view.left + _rng.nextDouble() * view.width,
              view.top + view.height * (0.3 + 0.6 * _rng.nextDouble())),
          element: WeaponElement.iron,
          lightning: true,
          color: const Color(0xFFFFF27A)));
    }
    game.flash(const Color(0xFFDDE8FF), 0.1);
    game.shake(5);
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect;
    final a = math.min(1.0, math.min(_t / 0.3, (duration - _t) / 0.4));
    _f.color = Color.fromRGBO(12, 14, 34, 0.42 * a);
    canvas.drawRect(view.inflate(40), _f);
    // Rolling storm clouds along the top of the screen.
    for (var i = 0; i < 9; i++) {
      final cx = view.left +
          ((i * 97.0 + _t * (22 + i * 4)) % (view.width + 240)) -
          120;
      final cy = view.top + 50 + (i % 3) * 34.0;
      _f.color = Color.fromRGBO(34 + i * 3, 36 + i * 3, 62, 0.85 * a);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 250, height: 96), _f);
      _f.color = Color.fromRGBO(70, 76, 120, 0.5 * a);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx - 20, cy - 16), width: 150, height: 50),
          _f);
    }
  }
}
