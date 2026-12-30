import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/weapon_config.dart';
import '../../knight_game.dart';
import '../../rendering/weapon_painter.dart';
import '../effects/hit_burst.dart';
import 'shock_ring.dart';

/// Base for timed skill effects with a shared paint.
abstract class _Skill extends PositionComponent
    with HasGameReference<KnightGame> {
  _Skill(this.life, {super.position, super.priority = 100000});

  final double life;
  double t = 0, _tick = 0;
  final Paint p = Paint();
  final Path path = Path();

  /// True once every [every] seconds.
  bool tick(double every) {
    if (_tick > 0) return false;
    _tick = every;
    return true;
  }

  @override
  void update(double dt) {
    t += dt;
    _tick -= dt;
    if (t >= life) removeFromParent();
  }

  double get fade => ((life - t) / 0.4).clamp(0.0, 1.0);
}

/// Ice vortex that drags enemies to its centre and grinds them.
class Blizzard extends _Skill {
  Blizzard({required Vector2 at, required this.color})
      : super(2.6, position: at, priority: -1);
  final Color color;
  static const double radius = 170;

  @override
  void update(double dt) {
    super.update(dt);
    for (final e in game.pool.active) {
      if (!e.alive || e.config.boss) continue;
      final d = e.position.distanceTo(position);
      if (d < radius + 60 && d > 24) {
        e.position.add((position - e.position) / d * (150 * dt));
      }
    }
    if (tick(0.35)) {
      game.skills.hitArea(x, y, radius, 0.7, fx: false);
    }
  }

  @override
  void render(Canvas canvas) {
    final a = fade * (t / 0.25).clamp(0.0, 1.0);
    p
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.16 * a);
    canvas.drawCircle(Offset.zero, radius, p);
    p.style = PaintingStyle.stroke;
    for (var i = 0; i < 9; i++) {
      final r = radius * (0.2 + i * 0.09);
      p
        ..strokeWidth = 3
        ..color = Color.fromRGBO(220, 245, 255, 0.8 * a);
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r),
          t * (7 - i * 0.4) + i * 2.1, 1.5, false, p);
    }
    p.style = PaintingStyle.fill;
    for (var i = 0; i < 28; i++) {
      final r = radius * (1 - (t * 0.8 + i * 0.137) % 1);
      final ang = t * 5 + i * 1.3;
      p.color = Color.fromRGBO(255, 255, 255, a);
      canvas.drawCircle(
          Offset(math.cos(ang) * r, math.sin(ang) * r - 12), 2.4, p);
    }
  }
}

/// Burning arrows pouring into a circle.
class ArrowRain extends _Skill {
  ArrowRain({required Vector2 at, required this.color})
      : super(2.2, position: at);
  final Color color;
  static const double radius = 150;

  @override
  void update(double dt) {
    super.update(dt);
    if (tick(0.3)) {
      game.skills.hitArea(x, y, radius, 1.1, fx: false);
      game.shake(3);
    }
  }

  @override
  void render(Canvas canvas) {
    p
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color.withValues(alpha: 0.7 * fade);
    canvas.drawCircle(Offset.zero, radius, p);
    for (var i = 0; i < 34; i++) {
      final f = (t * 2.2 + i * 0.31) % 1;
      final ang = i * 2.4, r = radius * math.sqrt((i * 0.618) % 1);
      final gx = math.cos(ang) * r, gy = math.sin(ang) * r * 0.8;
      final y = gy - (1 - f) * 300;
      p
        ..strokeWidth = 7
        ..color = color.withValues(alpha: 0.3 * fade);
      canvas.drawLine(Offset(gx - 8, y - 34), Offset(gx, y), p);
      p
        ..strokeWidth = 2.4
        ..color = Color.fromRGBO(255, 240, 190, fade);
      canvas.drawLine(Offset(gx - 5, y - 20), Offset(gx, y), p);
      if (f > 0.85) {
        p
          ..style = PaintingStyle.fill
          ..color = color.withValues(alpha: 0.6 * fade);
        canvas.drawCircle(Offset(gx, gy), 9, p);
        p.style = PaintingStyle.stroke;
      }
    }
  }
}

/// A holy beam that sweeps a full circle around the knight.
class StarBeam extends _Skill {
  StarBeam({required this.start, required this.color}) : super(1.6);
  final double start;
  final Color color;
  static const double length = 330;

  double get _angle => start + t / life * math.pi * 2.2;

  @override
  void update(double dt) {
    super.update(dt);
    position.setFrom(game.player.position + Vector2(0, -28));
    if (!tick(0.08)) return;
    final a = _angle;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      if (i >= list.length) continue;
      final e = list[i];
      if (!e.alive) continue;
      final dx = e.x - x, dy = e.y - 24 - y;
      if (dx * dx + dy * dy > length * length) continue;
      var diff = (math.atan2(dy, dx) - a) % (math.pi * 2);
      if (diff > math.pi) diff = math.pi * 2 - diff;
      if (diff.abs() < 0.3) game.skills.strike(e, 0.9, a, fx: false);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.rotate(_angle);
    final a = fade;
    for (final (w, c) in [
      (54.0, color.withValues(alpha: 0.22 * a)),
      (30.0, color.withValues(alpha: 0.5 * a)),
      (12.0, Color.fromRGBO(255, 255, 255, a)),
    ]) {
      path
        ..reset()
        ..moveTo(0, -4)
        ..lineTo(length, -w / 2)
        ..lineTo(length, w / 2)
        ..lineTo(0, 4)
        ..close();
      p.color = c;
      canvas.drawPath(path, p);
    }
    p.color = Color.fromRGBO(255, 255, 255, a);
    canvas.drawCircle(Offset.zero, 14 + math.sin(t * 30) * 3, p);
    for (var i = 0; i < 12; i++) {
      final f = (t * 2 + i * 0.29) % 1;
      canvas.drawCircle(
          Offset(f * length, math.sin(i * 3.1 + t * 9) * 26 * f), 2.6, p);
    }
  }
}

/// Explosive bolts that drop on random enemies one after another.
class Bombardment extends _Skill {
  Bombardment({required this.color}) : super(1.8, priority: 90000);
  final Color color;
  final math.Random _rng = math.Random();
  int _left = 9;

  @override
  void update(double dt) {
    super.update(dt);
    if (_left <= 0 || !tick(0.15)) return;
    _left--;
    final alive = [
      for (final e in game.pool.active)
        if (e.alive && e.position.distanceTo(game.player.position) < 340) e
    ];
    final at = alive.isEmpty
        ? game.player.position +
            Vector2(_rng.nextDouble() * 300 - 150, _rng.nextDouble() * 300 - 150)
        : alive[_rng.nextInt(alive.length)].position.clone();
    game.world.add(ShockRing(
        at: at, maxRadius: 80, mult: 0, color: color, visualOnly: true));
    game.world.add(
        HitBurst(at: at + Vector2(0, -16), color: color, big: true));
    game.skills.hitArea(at.x, at.y, 72, 2.4);
    game.shake(7);
  }
}

/// Pillars of dragon fire erupting one by one along a line.
class FlamePillars extends _Skill {
  FlamePillars({required Vector2 at, required this.angle2, required this.color})
      : super(1.5, position: at.clone());
  final double angle2;
  final Color color;
  static const int count = 7;
  static const double gap = 62, delay = 0.1, burn = 0.6;
  int _hit = 0;

  Offset _spot(int i) => Offset(math.cos(angle2) * (60 + i * gap),
      math.sin(angle2) * (60 + i * gap));

  @override
  void update(double dt) {
    super.update(dt);
    if (_hit < count && t >= _hit * delay) {
      final s = _spot(_hit++);
      game.skills.hitArea(x + s.dx, y + s.dy, 58, 3.0, fx: false);
      game.shake(6);
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < count; i++) {
      final f = (t - i * delay) / burn;
      if (f < 0 || f > 1) continue;
      final s = _spot(i);
      final h = 150 * math.sin((f * 1.4).clamp(0.0, 1.0) * math.pi / 2);
      final a = 1 - f * f;
      p.color = color.withValues(alpha: 0.45 * a);
      canvas.drawOval(Rect.fromCenter(center: s, width: 92, height: 34), p);
      for (final (w, c) in [
        (34.0, color.withValues(alpha: 0.85 * a)),
        (22.0, Color.fromRGBO(255, 170, 50, a)),
        (10.0, Color.fromRGBO(255, 245, 190, a)),
      ]) {
        final sway = math.sin(t * 22 + i + w) * 8;
        path
          ..reset()
          ..moveTo(s.dx - w, s.dy)
          ..quadraticBezierTo(
              s.dx - w * 1.2, s.dy - h * 0.6, s.dx + sway, s.dy - h)
          ..quadraticBezierTo(
              s.dx + w * 1.2, s.dy - h * 0.6, s.dx + w, s.dy)
          ..close();
        p.color = c;
        canvas.drawPath(path, p);
      }
    }
  }
}

/// A spinning scythe that flies out and comes back to the knight.
class ReaperBlade extends _Skill {
  ReaperBlade({required this.angle2, required this.weapon}) : super(1.4);
  final double angle2;
  final WeaponDef weapon;
  final WeaponPainter _painter = WeaponPainter();

  @override
  void update(double dt) {
    super.update(dt);
    final f = t / life;
    final reach = math.sin(f * math.pi) * 250;
    final a = angle2 + f * 2.4;
    position.setFrom(game.player.position +
        Vector2(math.cos(a) * reach, math.sin(a) * reach));
    if (tick(0.18)) {
      if (game.skills.hitArea(x, y, 52, 1.5, fx: false) > 0) {
        game.player.heal(2);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.translate(0, -28);
    p.color = weapon.fxColor.withValues(alpha: 0.25);
    canvas.drawCircle(Offset.zero, 46, p);
    canvas.rotate(t * 18);
    canvas.scale(1.3);
    canvas.translate(-24, 0);
    _painter.paint(canvas, weapon, t);
  }
}
