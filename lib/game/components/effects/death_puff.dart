import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Enemy death: the body bursts into smoke and a small soul wisp rises.
class DeathPuff extends PositionComponent {
  DeathPuff({required Vector2 at, required this.color, this.scale2 = 1})
      : _seed = at.x * 0.53 + at.y * 0.91,
        super(position: at.clone(), priority: at.y.toInt() + 1);

  static const double life = 0.6;
  final Color color;
  final double scale2;
  final double _seed;
  double _t = 0;
  final Paint _f = Paint();

  double _n(int i) {
    final v = math.sin(_seed + i * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = _t / life;
    final a = (1 - p).clamp(0.0, 1.0);
    canvas.scale(scale2);
    for (var i = 0; i < 9; i++) {
      final ang = _n(i) * math.pi * 2;
      final d = (10 + _n(i + 9) * 26) * (1 - (1 - p) * (1 - p));
      final y = -8 - _n(i + 18) * 44 - 18 * p;
      _f.color = (i.isEven ? color : const Color(0xFFDDDDDD))
          .withValues(alpha: 0.7 * a);
      canvas.drawCircle(
          Offset(math.cos(ang) * d, y + math.sin(ang) * d * 0.4),
          (5 + _n(i + 27) * 7) * (0.6 + p * 0.8),
          _f);
    }
    // Soul wisp.
    final sy = -40 - 70 * p;
    final sx = math.sin(p * 9) * 6;
    _f.color = Color.fromRGBO(200, 240, 255, 0.35 * a);
    canvas.drawCircle(Offset(sx, sy), 9, _f);
    _f.color = Color.fromRGBO(240, 252, 255, 0.9 * a);
    canvas.drawCircle(Offset(sx, sy), 4, _f);
    canvas.drawCircle(Offset(sx - math.sin(p * 9 - 0.6) * 3, sy + 8), 2.4, _f);
  }
}
