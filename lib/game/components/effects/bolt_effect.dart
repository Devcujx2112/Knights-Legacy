import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Jagged chain-lightning line between two world points.
class BoltEffect extends PositionComponent {
  BoltEffect({required Vector2 from, required Vector2 to})
      : _d = to - from,
        super(position: from.clone(), priority: 100000);

  final Vector2 _d;
  double _t = 0;
  static const _life = 0.16;
  final Path _path = Path();
  final Paint _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= _life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final len = _d.length;
    if (len < 1) return;
    final nx = -_d.y / len, ny = _d.x / len;
    final frame = (_t * 60).floor();
    _path
      ..reset()
      ..moveTo(0, 0);
    const seg = 7;
    for (var i = 1; i < seg; i++) {
      final f = i / seg;
      final v = math.sin((frame + i) * 91.7 + i * 13.3) * 12;
      _path.lineTo(_d.x * f + nx * v, _d.y * f + ny * v);
    }
    _path.lineTo(_d.x, _d.y);
    final a = 1 - _t / _life;
    _p
      ..strokeWidth = 7
      ..color = const Color(0xFFA8C8FF).withValues(alpha: 0.35 * a);
    canvas.drawPath(_path, _p);
    _p
      ..strokeWidth = 2
      ..color = const Color(0xFFFFFDE0).withValues(alpha: a);
    canvas.drawPath(_path, _p);
  }
}
