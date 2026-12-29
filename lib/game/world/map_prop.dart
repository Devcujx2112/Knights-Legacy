import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../data/configs/stage_config.dart';

/// Region decoration (tree, pine, cactus, pillar, dead tree, crystal),
/// y-sorted with characters so they can walk behind it.
class MapProp extends PositionComponent {
  MapProp({required Vector2 at, required this.scale2, required this.theme})
      : super(position: at, priority: at.y.toInt());

  final double scale2;
  final MapTheme theme;
  double _t = 0;
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Path _path = Path();

  @override
  void update(double dt) => _t += dt;

  @override
  void render(Canvas canvas) {
    canvas.scale(scale2);
    final sway = math.sin(_t * 0.9 + position.x * 0.01) * 2.2;
    final a = theme.propA, b = theme.propB, c = theme.propC;
    _f.color = const Color(0x55000000);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(8, 2), width: 80, height: 24), _f);
    switch (theme.prop) {
      case PropKind.tree:
        _trunk(canvas, 48);
        _f.color = a;
        canvas.drawCircle(Offset(sway * 0.4 - 20, -62), 28, _f);
        canvas.drawCircle(Offset(sway * 0.4 + 22, -60), 27, _f);
        canvas.drawCircle(Offset(sway * 0.7, -84), 32, _f);
        _f.color = b;
        canvas.drawCircle(Offset(sway * 0.6 - 16, -70), 21, _f);
        canvas.drawCircle(Offset(sway * 0.6 + 14, -66), 19, _f);
        canvas.drawCircle(Offset(sway - 2, -92), 24, _f);
        _f.color = c;
        canvas.drawCircle(Offset(sway - 12, -98), 13, _f);
        canvas.drawCircle(Offset(sway * 0.8 - 24, -76), 9, _f);
      case PropKind.pine:
        _trunk(canvas, 30);
        for (var i = 0; i < 3; i++) {
          final y = -24.0 - i * 30;
          final w = 46.0 - i * 10;
          final sx = sway * (0.3 + i * 0.3);
          _tri(canvas, Offset(-w, y), Offset(sx, y - 50), Offset(w, y), a);
          _tri(canvas, Offset(-w, y), Offset(sx, y - 50), Offset(-w * 0.1, y), b);
          // Snow cap.
          _tri(canvas, Offset(-w * 0.45, y - 27), Offset(sx, y - 50),
              Offset(w * 0.45, y - 27), c);
        }
      case PropKind.cactus:
        _f.color = a;
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(-11, -86, 22, 88),
                const Radius.circular(11)),
            _f);
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -58, 26, 12),
                const Radius.circular(6)),
            _f);
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -78, 12, 30),
                const Radius.circular(6)),
            _f);
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(8, -44, 26, 12),
                const Radius.circular(6)),
            _f);
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(22, -66, 12, 32),
                const Radius.circular(6)),
            _f);
        _f.color = b;
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(-11, -86, 9, 86),
                const Radius.circular(8)),
            _f);
        _f.color = c;
        canvas.drawCircle(const Offset(0, -88), 5, _f);
      case PropKind.pillar:
        _f.color = a;
        canvas.drawRect(const Rect.fromLTWH(-24, -12, 48, 14), _f);
        _f.color = b;
        canvas.drawRect(const Rect.fromLTWH(-17, -92, 34, 82), _f);
        _f.color = c;
        canvas.drawRect(const Rect.fromLTWH(-17, -92, 11, 82), _f);
        _f.color = a;
        // Broken top.
        _path
          ..reset()
          ..moveTo(-21, -92)
          ..lineTo(-21, -104)
          ..lineTo(-6, -110)
          ..lineTo(2, -100)
          ..lineTo(12, -108)
          ..lineTo(21, -98)
          ..lineTo(21, -92)
          ..close();
        canvas.drawPath(_path, _f);
        _l
          ..strokeWidth = 1.5
          ..color = const Color(0x55000000);
        canvas.drawLine(const Offset(2, -80), const Offset(-4, -52), _l);
        canvas.drawLine(const Offset(-4, -52), const Offset(6, -30), _l);
      case PropKind.deadTree:
        _l
          ..strokeWidth = 12
          ..color = a;
        canvas.drawLine(const Offset(0, 0), Offset(sway * 0.3, -60), _l);
        _l.strokeWidth = 6;
        canvas.drawLine(Offset(sway * 0.3, -44), Offset(-30 + sway, -82), _l);
        canvas.drawLine(Offset(sway * 0.3, -56), Offset(28 + sway, -96), _l);
        _l.strokeWidth = 3;
        _l.color = b;
        canvas.drawLine(Offset(-30 + sway, -82), Offset(-46 + sway, -96), _l);
        canvas.drawLine(Offset(-30 + sway, -82), Offset(-26 + sway, -104), _l);
        canvas.drawLine(Offset(28 + sway, -96), Offset(44 + sway, -104), _l);
        canvas.drawLine(Offset(28 + sway, -96), Offset(22 + sway, -116), _l);
        // Embers.
        for (var i = 0; i < 4; i++) {
          final f = (_t * 0.5 + i * 0.27) % 1;
          _f.color = c.withValues(alpha: 1 - f);
          canvas.drawCircle(
              Offset(math.sin(i * 2.4 + _t) * 24, -40 - f * 80), 2.2, _f);
        }
      case PropKind.crystal:
        final glow = 0.5 + 0.5 * math.sin(_t * 2 + position.x);
        _f.color = c.withValues(alpha: 0.18 + 0.12 * glow);
        canvas.drawCircle(const Offset(0, -50), 60, _f);
        _tri(canvas, const Offset(-30, 0), const Offset(-18, -62),
            const Offset(-4, 0), a);
        _tri(canvas, const Offset(4, 0), const Offset(24, -74),
            const Offset(34, 0), a);
        _tri(canvas, const Offset(-16, 0), const Offset(2, -112),
            const Offset(20, 0), b);
        _tri(canvas, const Offset(-16, 0), const Offset(2, -112),
            const Offset(0, 0), c);
    }
  }

  void _trunk(Canvas canvas, double h) {
    _f.color = const Color(0xFF4A3323);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-8, -h + 2, 16, h),
            const Radius.circular(4)),
        _f);
    _f.color = const Color(0xFF6B4A32);
    canvas.drawRect(Rect.fromLTWH(-8, -h + 2, 6, h - 2), _f);
  }

  void _tri(Canvas canvas, Offset p1, Offset p2, Offset p3, Color color) {
    _path
      ..reset()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    _f.color = color;
    canvas.drawPath(_path, _f);
  }
}
