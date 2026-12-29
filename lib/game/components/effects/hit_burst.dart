import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Radial spark burst on hit. One component draws all sparks (no per-particle
/// components).
class HitBurst extends PositionComponent {
  HitBurst({required Vector2 at, required this.color, this.big = false})
      : _seed = at.x * 0.37 + at.y * 0.11,
        super(position: at.clone(), priority: 100000);

  final Color color;
  final bool big;
  final double _seed;
  double _t = 0;
  static const _life = 0.28;
  final Paint _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= _life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = _t / _life;
    final n = big ? 12 : 8;
    final reach = big ? 34.0 : 22.0;
    _p
      ..strokeWidth = big ? 3 : 2.2
      ..color = color.withValues(alpha: 1 - p);
    for (var i = 0; i < n; i++) {
      final a = _seed + i * (math.pi * 2 / n) + (i.isEven ? 0.2 : -0.15);
      final r0 = reach * p * 0.7, r1 = reach * (0.35 + p);
      canvas.drawLine(Offset(math.cos(a) * r0, math.sin(a) * r0),
          Offset(math.cos(a) * r1, math.sin(a) * r1), _p);
    }
    _p
      ..strokeWidth = 2
      ..color = const Color(0xFFFFFFFF).withValues(alpha: (1 - p * 2).clamp(0, 1));
    canvas.drawCircle(Offset.zero, 4 + reach * 0.5 * p, _p);
  }
}
