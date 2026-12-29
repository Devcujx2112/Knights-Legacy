import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Spear skill: ghostly after-images left along the dash path.
class DashTrail extends PositionComponent {
  DashTrail({
    required Vector2 at,
    required double angle,
    required this.length,
    required this.color,
  })  : _cx = math.cos(angle),
        _sy = math.sin(angle),
        super(position: at.clone(), priority: 100000);

  static const double life = 0.55;
  final double length;
  final Color color;
  final double _cx, _sy;
  double _t = 0;
  final Paint _f = Paint();

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    const n = 7;
    for (var i = 0; i < n; i++) {
      final f = i / (n - 1);
      // Ghosts nearer the start fade first.
      final a = (1 - _t / life - (1 - f) * 0.35).clamp(0.0, 1.0);
      if (a <= 0) continue;
      final o = Offset(_cx * length * f, _sy * length * f);
      _f.color = color.withValues(alpha: 0.35 * a);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: o.translate(0, -30), width: 26, height: 56),
              const Radius.circular(12)),
          _f);
      _f.color = const Color(0xFFFFFFFF).withValues(alpha: 0.5 * a);
      canvas.drawCircle(o.translate(0, -52), 8, _f);
    }
  }
}
