import 'dart:ui';

import 'package:flame/components.dart';

/// Greatsword/spear skill visual: a long blade of light along a line.
/// (Damage is applied instantly by SkillSystem.)
class LineSlash extends PositionComponent {
  LineSlash({
    required Vector2 at,
    required double angle,
    required this.length,
    required this.halfWidth,
    required this.color,
  }) : super(position: at.clone(), angle: angle, priority: 100000);

  static const double life = 0.38;
  final double length;
  final double halfWidth;
  final Color color;
  double _t = 0;
  final Path _path = Path();
  final Paint _p = Paint();

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) removeFromParent();
  }

  void _blade(Canvas canvas, double len, double hw, Color c) {
    _path
      ..reset()
      ..moveTo(0, 0)
      ..lineTo(len * 0.25, -hw)
      ..lineTo(len, 0)
      ..lineTo(len * 0.25, hw)
      ..close();
    _p.color = c;
    canvas.drawPath(_path, _p);
  }

  @override
  void render(Canvas canvas) {
    final p = _t / life;
    final a = (1 - p).clamp(0.0, 1.0);
    final len = length * (0.55 + 0.45 * (p * 4).clamp(0.0, 1.0));
    final hw = halfWidth * (1 - p * 0.6);
    _blade(canvas, len * 1.04, hw * 1.5, color.withValues(alpha: 0.22 * a));
    _blade(canvas, len, hw, color.withValues(alpha: 0.85 * a));
    _blade(canvas, len * 0.96, hw * 0.35,
        const Color(0xFFFFFFFF).withValues(alpha: a));
  }
}
