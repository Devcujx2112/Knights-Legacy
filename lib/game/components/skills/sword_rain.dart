import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import 'skill_fx.dart';

/// Heaven's Blade skill: a rune circle opens and swords of light rain down.
class SwordRain extends PositionComponent with HasGameReference<KnightGame> {
  SwordRain({required Vector2 at}) : super(position: at.clone(), priority: 100000);

  static const int count = 30;
  static const double stagger = 0.07;
  static const double fall = 0.26;
  static const double stuck = 0.55;
  static const double radius = 270;
  final List<double> _tx = [], _ty = [];
  final List<bool> _done = List.filled(count, false);
  double _t = 0;
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()..style = PaintingStyle.stroke;

  @override
  Future<void> onLoad() async {
    final rng = math.Random();
    final near = [
      for (final e in game.pool.active)
        if (e.alive && e.position.distanceTo(position) < radius + 60) e
    ];
    for (var i = 0; i < count; i++) {
      // Two in three swords home in on an enemy; the rest fall at random.
      if (near.isNotEmpty && i % 3 != 2) {
        final e = near[i % near.length];
        _tx.add(e.x - x + rng.nextDouble() * 24 - 12);
        _ty.add(e.y - y + rng.nextDouble() * 16 - 8);
      } else {
        final a = rng.nextDouble() * math.pi * 2;
        final d = math.sqrt(rng.nextDouble()) * radius;
        _tx.add(math.cos(a) * d);
        _ty.add(math.sin(a) * d * 0.62);
      }
    }
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= count * stagger + fall + stuck + 0.3) {
      removeFromParent();
      return;
    }
    for (var i = 0; i < _tx.length; i++) {
      if (_done[i] || _t < 0.3 + i * stagger + fall) continue;
      _done[i] = true;
      game.skills.hitArea(x + _tx[i], y + _ty[i], 78, 2.0, fx: false);
      if (i % 3 == 0) game.shake(4);
    }
  }

  @override
  void render(Canvas canvas) {
    final total = count * stagger + fall + stuck + 0.3;
    final env = math.min(1.0, math.min(_t / 0.3, (total - _t) / 0.4));
    SkillFx.magicCircle(
        canvas, Offset.zero, radius, _t, const Color(0xFFFFE9A0), env);
    _f.color = Color.fromRGBO(255, 244, 190, 0.10 * env);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset.zero, width: radius * 2, height: radius * 1.2),
        _f);
    for (var i = 0; i < _tx.length; i++) {
      final lt = _t - 0.3 - i * stagger;
      if (lt < 0 || lt > fall + stuck) continue;
      final o = Offset(_tx[i], _ty[i]);
      final landed = lt >= fall;
      final a = landed ? (1 - (lt - fall) / stuck).clamp(0.0, 1.0) : 1.0;
      final hgt = landed ? 0.0 : 640 * (1 - lt / fall);
      final tip = o.translate(0, -hgt);
      if (!landed) {
        // Light streak behind the falling sword.
        _f.color = const Color(0x44FFF4BE);
        canvas.drawRect(Rect.fromLTWH(tip.dx - 5, tip.dy - 260, 10, 200), _f);
      } else {
        final p = (lt - fall) / stuck;
        _l
          ..strokeWidth = 4 * a + 0.5
          ..color = const Color(0xFFFFF0B0).withValues(alpha: a);
        canvas.drawOval(
            Rect.fromCenter(
                center: o, width: 30 + 130 * p, height: 12 + 60 * p),
            _l);
        _f.color = const Color(0xFFFFF8D8).withValues(alpha: 0.35 * a);
        canvas.drawRect(Rect.fromLTWH(o.dx - 9, o.dy - 300, 18, 300), _f);
      }
      // The sword, point down.
      _f.color = const Color(0xFFFFE9A0).withValues(alpha: 0.35 * a);
      canvas.drawRect(Rect.fromLTWH(tip.dx - 13, tip.dy - 96, 26, 96), _f);
      _path
        ..reset()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx - 7, tip.dy - 16)
        ..lineTo(tip.dx - 7, tip.dy - 66)
        ..lineTo(tip.dx + 7, tip.dy - 66)
        ..lineTo(tip.dx + 7, tip.dy - 16)
        ..close();
      _f.color = const Color(0xFFFFFDF0).withValues(alpha: a);
      canvas.drawPath(_path, _f);
      _f.color = const Color(0xFFFFC53D).withValues(alpha: a);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(tip.dx - 17, tip.dy - 72, 34, 7),
              const Radius.circular(3)),
          _f);
      canvas.drawRect(Rect.fromLTWH(tip.dx - 3, tip.dy - 90, 6, 18), _f);
      canvas.drawCircle(tip.translate(0, -92), 5, _f);
    }
  }
}
