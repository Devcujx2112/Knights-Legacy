import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../enemies/enemy.dart';

/// Storm Saber skill: the knight blinks from enemy to enemy as a bolt of
/// lightning, slashing each one.
class ChainFlash extends PositionComponent with HasGameReference<KnightGame> {
  ChainFlash() : super(priority: 100000);

  static const int maxJumps = 10;
  static const double step = 0.075;
  static const double linger = 0.45;
  final List<Offset> _pts = [];
  final Set<Enemy> _hit = {};
  double _t = 0, _next = 0, _end = -1;
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  Future<void> onLoad() async {
    final p = game.player;
    _pts.add(Offset(p.x, p.y - 28));
    p.invulnerable(maxJumps * step + 0.3);
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_end >= 0) {
      if (_t - _end >= linger) removeFromParent();
      return;
    }
    if (_t < _next) return;
    _next = _t + step;
    final p = game.player;
    Enemy? best;
    var bd = 300.0;
    for (final e in game.pool.active) {
      if (!e.alive || _hit.contains(e)) continue;
      final d = e.position.distanceTo(p.position);
      if (d < bd) {
        bd = d;
        best = e;
      }
    }
    if (best == null || _hit.length >= maxJumps) {
      _end = _t;
      return;
    }
    _hit.add(best);
    final ang = math.atan2(best.y - p.y, best.x - p.x);
    // Land just past the target, facing back at it.
    p.position.setValues(
        best.x + math.cos(ang) * 26, best.y + math.sin(ang) * 26);
    p.swingToward(ang + math.pi);
    _pts.add(Offset(best.x, best.y - 28));
    game.skills.strike(best, 2.6, ang);
    game.shake(5);
  }

  @override
  void render(Canvas canvas) {
    if (_pts.length < 2) return;
    final a = _end < 0 ? 1.0 : (1 - (_t - _end) / linger).clamp(0.0, 1.0);
    final frame = (_t * 30).floor();
    for (var k = 0; k < 2; k++) {
      _path
        ..reset()
        ..moveTo(_pts[0].dx, _pts[0].dy);
      for (var i = 1; i < _pts.length; i++) {
        final from = _pts[i - 1], to = _pts[i];
        final d = to - from;
        final len = d.distance;
        if (len < 1) continue;
        final nx = -d.dy / len, ny = d.dx / len;
        for (var s = 1; s <= 4; s++) {
          final f = s / 4;
          final j = s == 4
              ? 0.0
              : math.sin((frame + i * 7 + s * 3 + k * 11) * 12.9898) * 16;
          _path.lineTo(from.dx + d.dx * f + nx * j, from.dy + d.dy * f + ny * j);
        }
      }
      _l
        ..strokeWidth = 13
        ..color = const Color(0xFF8FB4FF).withValues(alpha: 0.3 * a);
      canvas.drawPath(_path, _l);
      _l
        ..strokeWidth = 3
        ..color = (k == 0 ? const Color(0xFFFFFFFF) : const Color(0xFFFFF27A))
            .withValues(alpha: a);
      canvas.drawPath(_path, _l);
    }
    // After-image at every strike point.
    for (var i = 1; i < _pts.length; i++) {
      _f.color = const Color(0xFFDDE8FF).withValues(alpha: 0.5 * a);
      canvas.drawCircle(_pts[i], 16 + 10 * (1 - a), _f);
      _l
        ..strokeWidth = 3
        ..color = const Color(0xFFFFFFFF).withValues(alpha: a);
      canvas.drawLine(
          _pts[i].translate(-24, -14), _pts[i].translate(24, 14), _l);
    }
  }
}
