import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Short-lived weapon swing arc. Colour comes from the weapon's element and
/// thickness from its rarity tier.
class SlashEffect extends PositionComponent {
  SlashEffect({
    required Vector2 at,
    required this.angle0,
    required this.radius,
    this.sweep = math.pi * 0.9,
    this.crit = false,
    this.color = const Color(0xFFE6F2FF),
    this.tier = 0,
  }) : super(position: at.clone(), priority: 100000);

  final double angle0;
  final double radius;
  final double sweep;
  final bool crit;
  final Color color;
  final int tier;
  double _t = 0;
  static const _life = 0.2;
  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= _life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = (_t / _life).clamp(0.0, 1.0);
    final a = 1 - p;
    final cur = sweep * (0.35 + 0.65 * p);
    final start = angle0 - sweep / 2;
    final rect =
        Rect.fromCircle(center: Offset.zero, radius: radius * (0.75 + 0.25 * p));
    final w = 7.0 + tier * 1.6 + (crit ? 4 : 0);
    _paint
      ..strokeWidth = w * 2.4
      ..color = color.withValues(alpha: 0.22 * a);
    canvas.drawArc(rect, start, cur, false, _paint);
    _paint
      ..strokeWidth = w
      ..color = (crit ? const Color(0xFFFFD54A) : color).withValues(alpha: a);
    canvas.drawArc(rect, start, cur, false, _paint);
    _paint
      ..strokeWidth = w * 0.3
      ..color = const Color(0xFFFFFFFF).withValues(alpha: a);
    canvas.drawArc(rect, start + cur * 0.15, cur * 0.8, false, _paint);
  }
}
