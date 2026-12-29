import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../enemies/enemy.dart';
import 'shock_ring.dart';

/// Blazing Flame Sword skill: a phoenix flies out, scorching a trail of fire,
/// then detonates.
class Phoenix extends PositionComponent with HasGameReference<KnightGame> {
  Phoenix({required Vector2 at, required double angle})
      : _cx = math.cos(angle),
        _sy = math.sin(angle),
        _angle = angle,
        _ox = at.x,
        _oy = at.y,
        super(priority: 100000);

  static const double speed = 440;
  static const double flight = 1.25;
  static const double life = 3.0;
  final double _cx, _sy, _angle, _ox, _oy;
  double _t = 0, _burnTick = 0;
  bool _exploded = false;
  final Set<Enemy> _hit = {};
  final Path _path = Path();
  final Paint _f = Paint();

  double get _dist => speed * math.min(_t, flight);

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    final bx = _ox + _cx * _dist, by = _oy + _sy * _dist;
    if (_t < flight) {
      final list = game.pool.active;
      for (var i = list.length - 1; i >= 0; i--) {
        final e = list[i];
        if (!e.alive || _hit.contains(e)) continue;
        final dx = e.x - bx, dy = e.y - by;
        final r = 78 + e.radius;
        if (dx * dx + dy * dy > r * r) continue;
        _hit.add(e);
        game.skills.strike(e, 4, _angle);
      }
    } else if (!_exploded) {
      _exploded = true;
      game.world.add(ShockRing(
          at: Vector2(bx, by),
          maxRadius: 190,
          mult: 3.5,
          color: const Color(0xFFFF7A2E)));
      game.flash(const Color(0xFFFF9A3D), 0.35);
      game.shake(16);
    }
    // The scorched trail keeps igniting whoever stands on it.
    _burnTick += dt;
    if (_burnTick >= 0.3) {
      _burnTick = 0;
      final dmg = game.player.damage * 0.5;
      for (final e in game.pool.active) {
        if (!e.alive) continue;
        final rx = e.x - _ox, ry = e.y - _oy;
        final along = rx * _cx + ry * _sy;
        final side = (-rx * _sy + ry * _cx).abs();
        if (along > 0 && along < _dist && side < 46) e.ignite(dmg, 1.2);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Burning trail on the ground.
    final trailA = ((life - _t) / 0.6).clamp(0.0, 1.0);
    final n = (_dist / 26).floor();
    for (var i = 0; i < n; i++) {
      final d = i * 26.0 + 10;
      final jx = math.sin(i * 5.3) * 14, jy = math.cos(i * 3.1) * 8;
      final o = Offset(_ox + _cx * d - _sy * jx, _oy + _sy * d + _cx * jx + jy);
      final h = 16 + math.sin(_t * 11 + i * 1.9) * 7 + (i % 3) * 5;
      _f.color = Color.fromRGBO(40, 22, 14, 0.5 * trailA);
      canvas.drawOval(Rect.fromCenter(center: o, width: 34, height: 12), _f);
      _flame(canvas, o, 9, h, trailA, const Color(0xFFFF5A1F));
      _flame(canvas, o, 5, h * 0.6, trailA, const Color(0xFFFFD23F));
    }
    if (_t >= flight) return;

    final bx = _ox + _cx * _dist, by = _oy + _sy * _dist - 34;
    final flap = math.sin(_t * 15);
    canvas.save();
    canvas.translate(bx, by);
    canvas.rotate(_angle);
    if (_cx < 0) canvas.scale(1, -1);
    _f.color = const Color(0x55FF7A2E);
    canvas.drawCircle(Offset.zero, 70, _f);
    // Long tail feathers.
    for (var i = -1; i <= 1; i++) {
      _path
        ..reset()
        ..moveTo(-14, i * 5.0)
        ..quadraticBezierTo(-60, i * 22 + math.sin(_t * 9 + i) * 12, -118,
            i * 30 + math.sin(_t * 7 + i * 2) * 16)
        ..quadraticBezierTo(-62, i * 12 + math.sin(_t * 9 + i) * 10, -14,
            i * 5.0 + 5)
        ..close();
      _f.color = i == 0 ? const Color(0xFFFFD23F) : const Color(0xFFFF5A1F);
      canvas.drawPath(_path, _f);
      _f.color = const Color(0xFFFFF3B0);
      canvas.drawCircle(
          Offset(-112, i * 30 + math.sin(_t * 7 + i * 2) * 16), 5, _f);
    }
    // Wings (mirrored), three feather layers each.
    for (final s in const [-1.0, 1.0]) {
      final lift = s * (34 + flap * 26);
      for (var k = 0; k < 3; k++) {
        final sweep = -18.0 - k * 22;
        final tip = lift * (1 - k * 0.22);
        _path
          ..reset()
          ..moveTo(8, s * 4)
          ..quadraticBezierTo(4, tip * 0.9, sweep - 26, tip * 1.25)
          ..quadraticBezierTo(sweep, tip * 0.5, -10, s * 6)
          ..close();
        _f.color = const [
          Color(0xFFE5361A),
          Color(0xFFFF7A2E),
          Color(0xFFFFC53D)
        ][k];
        canvas.drawPath(_path, _f);
      }
    }
    // Body, head, crest, beak.
    _f.color = const Color(0xFFFF9A2E);
    canvas.drawOval(const Rect.fromLTRB(-20, -11, 22, 11), _f);
    _f.color = const Color(0xFFFFE08A);
    canvas.drawOval(const Rect.fromLTRB(-10, -6, 18, 6), _f);
    _f.color = const Color(0xFFFFB02E);
    canvas.drawCircle(const Offset(26, 0), 9, _f);
    for (var i = -1; i <= 1; i++) {
      _path
        ..reset()
        ..moveTo(22, i * 3.0)
        ..lineTo(6, i * 10.0 - 4)
        ..lineTo(24, i * 3.0 + 3)
        ..close();
      _f.color = const Color(0xFFFF5A1F);
      canvas.drawPath(_path, _f);
    }
    _path
      ..reset()
      ..moveTo(33, -4)
      ..lineTo(46, 0)
      ..lineTo(33, 4)
      ..close();
    _f.color = const Color(0xFFFFF3B0);
    canvas.drawPath(_path, _f);
    _f.color = const Color(0xFF2A1208);
    canvas.drawCircle(const Offset(29, -3), 1.8, _f);
    canvas.restore();
  }

  void _flame(Canvas c, Offset o, double w, double h, double a, Color col) {
    _path
      ..reset()
      ..moveTo(o.dx - w, o.dy)
      ..quadraticBezierTo(o.dx - w * 0.6, o.dy - h * 0.5, o.dx, o.dy - h)
      ..quadraticBezierTo(o.dx + w * 0.6, o.dy - h * 0.5, o.dx + w, o.dy)
      ..close();
    _f.color = col.withValues(alpha: 0.9 * a);
    c.drawPath(_path, _f);
  }
}
