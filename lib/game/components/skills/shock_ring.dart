import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../enemies/enemy.dart';

/// Axe/hammer skill: an expanding ground shockwave. Each enemy is hit once,
/// when the ring front reaches it. The hammer version cracks the ground and
/// stuns.
class ShockRing extends PositionComponent with HasGameReference<KnightGame> {
  ShockRing({
    required Vector2 at,
    required this.maxRadius,
    required this.mult,
    required this.color,
    this.stun = 0,
    this.cracks = false,
    this.delay = 0,
    this.visualOnly = false,
  }) : super(position: at.clone(), priority: -1);

  static const double expand = 0.32;
  static const double life = 0.75;
  final double maxRadius;
  final double mult;
  final Color color;
  final double stun;
  final bool cracks;
  final double delay;
  final bool visualOnly;
  double _t = 0, _wait = 0;
  final Set<Enemy> _hit = {};
  final Path _path = Path();
  final Paint _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _fill = Paint();

  double get _r => maxRadius * math.min(1, _t / expand);

  @override
  void update(double dt) {
    if (_wait < delay) {
      _wait += dt;
      return;
    }
    _t += dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    if (visualOnly || _t > expand + 0.05) return;
    final r = _r;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (!e.alive || _hit.contains(e)) continue;
      final dx = e.x - x, dy = e.y - y;
      final rr = r + e.radius;
      if (dx * dx + dy * dy > rr * rr) continue;
      _hit.add(e);
      game.skills.strike(e, mult, math.atan2(dy, dx), stun: stun);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_wait < delay) return;
    final r = _r;
    final a = (1 - _t / life).clamp(0.0, 1.0);
    // Ground is viewed at a tilt, so the ring is a flattened ellipse.
    canvas.scale(1, 0.62);
    _fill.color = color.withValues(alpha: 0.16 * a);
    canvas.drawCircle(Offset.zero, r, _fill);
    if (cracks) {
      _p
        ..strokeWidth = 4
        ..color = const Color(0xFF1A1410).withValues(alpha: 0.85 * a);
      for (var i = 0; i < 9; i++) {
        final ang = i * math.pi * 2 / 9 + 0.3;
        _path
          ..reset()
          ..moveTo(0, 0);
        for (var s = 1; s <= 5; s++) {
          final rr = r * s / 5;
          final j = math.sin(i * 7.3 + s * 3.1) * 0.16;
          _path.lineTo(math.cos(ang + j) * rr, math.sin(ang + j) * rr);
        }
        canvas.drawPath(_path, _p);
      }
      _p
        ..strokeWidth = 1.6
        ..color = color.withValues(alpha: 0.9 * a);
      for (var i = 0; i < 9; i++) {
        final ang = i * math.pi * 2 / 9 + 0.3;
        canvas.drawLine(
            Offset(math.cos(ang) * r * 0.15, math.sin(ang) * r * 0.15),
            Offset(math.cos(ang) * r * 0.55, math.sin(ang) * r * 0.55),
            _p);
      }
    }
    if (cracks) {
      // Rock debris thrown into the air.
      for (var i = 0; i < 14; i++) {
        final ang = i * 2.399;
        final d = maxRadius * (0.2 + 0.7 * ((i * 37) % 10) / 10);
        final up = 150 + (i * 53 % 7) * 22.0;
        final hgt = up * _t - 420 * _t * _t;
        if (hgt < 0) continue;
        final s = 5.0 + (i % 4) * 2;
        _fill.color = Color.fromRGBO(92, 74, 58, a);
        canvas.drawRect(
            Rect.fromCenter(
                center: Offset(math.cos(ang) * d,
                    math.sin(ang) * d - hgt / 0.62),
                width: s,
                height: s * 1.5),
            _fill);
      }
    }
    _p
      ..strokeWidth = 30
      ..color = color.withValues(alpha: 0.25 * a);
    canvas.drawCircle(Offset.zero, r, _p);
    _p
      ..strokeWidth = 10
      ..color = color.withValues(alpha: a);
    canvas.drawCircle(Offset.zero, r, _p);
    _p
      ..strokeWidth = 3
      ..color = const Color(0xFFFFFFFF).withValues(alpha: a);
    canvas.drawCircle(Offset.zero, r, _p);
    _p
      ..strokeWidth = 5
      ..color = color.withValues(alpha: 0.6 * a);
    canvas.drawCircle(Offset.zero, r * 0.6, _p);
  }
}
