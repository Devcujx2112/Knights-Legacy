import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../enemies/enemy.dart';

/// Glacier Spear skill: a fan of ice lances shoots out, each piercing.
class FrostBarrage extends PositionComponent with HasGameReference<KnightGame> {
  FrostBarrage({required Vector2 at, required double angle})
      : _base = angle,
        super(position: at + Vector2(0, -28), priority: 100000);

  static const int count = 9;
  static const double stagger = 0.045;
  static const double speed = 760;
  static const double flight = 0.62;
  final double _base;
  double _t = 0;
  final List<Set<Enemy>> _hit = List.generate(count, (_) => {});
  final Path _path = Path();
  final Paint _f = Paint();

  // Fires from the centre outward: 0, +1, -1, +2, -2 ...
  double _angle(int i) {
    final k = (i + 1) ~/ 2 * (i.isOdd ? 1 : -1);
    return _base + k * 0.16;
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= count * stagger + flight) {
      removeFromParent();
      return;
    }
    final list = game.pool.active;
    for (var i = 0; i < count; i++) {
      final lt = _t - i * stagger;
      if (lt < 0 || lt > flight) continue;
      final a = _angle(i);
      final wx = x + math.cos(a) * speed * lt;
      final wy = y + math.sin(a) * speed * lt;
      for (var j = list.length - 1; j >= 0; j--) {
        final e = list[j];
        if (!e.alive || _hit[i].contains(e)) continue;
        final dx = e.x - wx, dy = e.y - 28 - wy;
        final r = 30 + e.radius;
        if (dx * dx + dy * dy > r * r) continue;
        _hit[i].add(e);
        game.skills.strike(e, 1.7, a, fx: _hit[i].length == 1);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < count; i++) {
      final lt = _t - i * stagger;
      if (lt < 0 || lt > flight) continue;
      final a = _angle(i);
      final fade = ((flight - lt) / 0.12).clamp(0.0, 1.0);
      canvas.save();
      canvas.rotate(a);
      canvas.translate(speed * lt, 0);
      // Frost trail.
      for (var k = 1; k <= 5; k++) {
        _f.color = Color.fromRGBO(190, 240, 255, (0.4 - k * 0.07) * fade);
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(-34.0 - k * 22, 0),
                width: 40,
                height: 13.0 - k * 1.6),
            _f);
      }
      // Lance: faceted crystal.
      _path
        ..reset()
        ..moveTo(34, 0)
        ..lineTo(4, -8)
        ..lineTo(-46, -3)
        ..lineTo(-46, 3)
        ..lineTo(4, 8)
        ..close();
      _f.color = const Color(0xFF6FC8EE).withValues(alpha: fade);
      canvas.drawPath(_path, _f);
      _path
        ..reset()
        ..moveTo(34, 0)
        ..lineTo(4, -8)
        ..lineTo(-46, -3)
        ..lineTo(-46, 0)
        ..close();
      _f.color = const Color(0xFFE4F8FF).withValues(alpha: fade);
      canvas.drawPath(_path, _f);
      canvas.restore();
    }
  }
}
