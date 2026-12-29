import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';

/// Inferno Greatsword skill: meteors crash onto the nearest enemies, leaving
/// burning craters.
class MeteorFall extends PositionComponent with HasGameReference<KnightGame> {
  MeteorFall() : super(priority: 100000);

  static const int count = 7;
  static const double stagger = 0.2;
  static const double fall = 0.5;
  static const double linger = 1.3;
  final List<double> _tx = [], _ty = [];
  final List<bool> _done = List.filled(count, false);
  double _t = 0;
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()..style = PaintingStyle.stroke;

  @override
  Future<void> onLoad() async {
    final p = game.player;
    final rng = math.Random();
    final near = [
      for (final e in game.pool.active)
        if (e.alive && e.position.distanceTo(p.position) < 480) e
    ]..sort((a, b) => a.position
        .distanceTo(p.position)
        .compareTo(b.position.distanceTo(p.position)));
    for (var i = 0; i < count; i++) {
      if (i < near.length) {
        _tx.add(near[i].x);
        _ty.add(near[i].y);
      } else {
        final a = rng.nextDouble() * math.pi * 2;
        final d = 90 + rng.nextDouble() * 200;
        _tx.add(p.x + math.cos(a) * d);
        _ty.add(p.y + math.sin(a) * d);
      }
    }
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= count * stagger + fall + linger) {
      removeFromParent();
      return;
    }
    for (var i = 0; i < _tx.length; i++) {
      if (_done[i] || _t < i * stagger + fall) continue;
      _done[i] = true;
      game.skills.hitArea(_tx[i], _ty[i], 105, 3.6);
      game.shake(11);
      game.flash(const Color(0xFFFF7A2E), 0.12);
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _tx.length; i++) {
      final lt = _t - i * stagger;
      if (lt < 0) continue;
      final o = Offset(_tx[i], _ty[i]);
      if (lt < fall) {
        final p = lt / fall;
        // Target marker closing in.
        _l
          ..strokeWidth = 3
          ..color = Color.fromRGBO(255, 80, 40, 0.5 + 0.5 * p);
        canvas.drawOval(
            Rect.fromCenter(
                center: o, width: 150 - 70 * p, height: (150 - 70 * p) * 0.6),
            _l);
        _f.color = Color.fromRGBO(255, 80, 40, 0.18 * p);
        canvas.drawOval(
            Rect.fromCenter(center: o, width: 150, height: 90), _f);
        // Falling rock with a flame tail, coming in diagonally.
        final m = o.translate(240 * (1 - p), -620 * (1 - p));
        for (var k = 5; k >= 1; k--) {
          final tt = m.translate(k * 13.0, -k * 33.0);
          _f.color = Color.fromRGBO(255, 120 + k * 22, 40, 0.85 - k * 0.14);
          canvas.drawCircle(tt, 22.0 - k * 3, _f);
        }
        _f.color = const Color(0xFF3A1D12);
        canvas.drawCircle(m, 22, _f);
        _f.color = const Color(0xFFFF8A2E);
        canvas.drawCircle(m.translate(-4, 5), 13, _f);
        _f.color = const Color(0xFFFFE08A);
        canvas.drawCircle(m.translate(-6, 8), 6, _f);
      } else {
        final a = (1 - (lt - fall) / linger).clamp(0.0, 1.0);
        // Crater with flickering flames.
        _f.color = Color.fromRGBO(24, 14, 10, 0.75 * a);
        canvas.drawOval(Rect.fromCenter(center: o, width: 130, height: 62), _f);
        _f.color = Color.fromRGBO(255, 106, 31, 0.45 * a);
        canvas.drawOval(Rect.fromCenter(center: o, width: 84, height: 38), _f);
        for (var k = 0; k < 7; k++) {
          final ang = k * 0.9 + i;
          final fo = o.translate(math.cos(ang) * 46, math.sin(ang) * 20);
          final h = 18 + math.sin(_t * 12 + k * 2.1) * 8;
          _path
            ..reset()
            ..moveTo(fo.dx - 7, fo.dy)
            ..quadraticBezierTo(fo.dx - 3, fo.dy - h * 0.5, fo.dx, fo.dy - h)
            ..quadraticBezierTo(fo.dx + 3, fo.dy - h * 0.5, fo.dx + 7, fo.dy)
            ..close();
          _f.color = (k.isEven
                  ? const Color(0xFFFF5A1F)
                  : const Color(0xFFFFD23F))
              .withValues(alpha: a);
          canvas.drawPath(_path, _f);
        }
      }
    }
  }
}
