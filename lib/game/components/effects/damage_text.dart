import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Floating text (damage numbers, pickup labels) that rises and fades.
class DamageText extends PositionComponent {
  DamageText({
    required Vector2 at,
    required double amount,
    bool crit = false,
  }) : this.label(
          at: at,
          text: crit ? '${amount.round()}!' : amount.round().toString(),
          color: crit ? const Color(0xFFFFD54A) : const Color(0xFFFFFFFF),
          fontSize: crit ? 26 : 18,
          rise: crit ? 70 : 50,
        );

  DamageText.label({
    required Vector2 at,
    required String text,
    required Color color,
    double fontSize = 16,
    this.rise = 45,
    this.life = 0.7,
  })  : _painter = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(blurRadius: 3, color: Color(0xFF000000)),
                Shadow(offset: Offset(1, 1), color: Color(0xFF000000)),
              ],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
        super(position: at.clone(), priority: 100000);

  final TextPainter _painter;
  final double rise;
  final double life;
  double _t = 0;
  final Paint _layer = Paint();

  @override
  void update(double dt) {
    _t += dt;
    position.y -= rise * dt;
    if (_t >= life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = _t / life;
    final alpha = p < 0.6 ? 1.0 : (1 - (p - 0.6) / 0.4).clamp(0.0, 1.0);
    final w = _painter.width, h = _painter.height;
    _layer.color = Color.fromRGBO(255, 255, 255, alpha);
    canvas.saveLayer(Rect.fromLTWH(-w / 2 - 4, -h / 2 - 4, w + 8, h + 8), _layer);
    _painter.paint(canvas, Offset(-w / 2, -h / 2));
    canvas.restore();
  }
}
