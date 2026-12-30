import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/weapon_config.dart';

/// Impact effect spawned on every enemy hit by a skill. Each element has its
/// own look: fire explosion, ice spikes, sky lightning, holy pillar, or a
/// steel cross-slash for non-elemental weapons.
class ElementStrike extends PositionComponent {
  ElementStrike(
      {required Vector2 at,
      required this.element,
      required this.color,
      this.lightning = false})
      : _seed = at.x * 0.731 + at.y * 0.377,
        super(position: at.clone(), priority: 100000);

  static const double life = 0.5;
  final WeaponElement element;
  final Color color;
  final bool lightning;
  final double _seed;
  double _t = 0;
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  double _n(int i) {
    final v = math.sin(_seed + i * 12.9898) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = (_t / life).clamp(0.0, 1.0);
    final a = 1 - p;
    if (lightning) {
      _lightning(canvas, p, a);
      return;
    }
    switch (element) {
      case WeaponElement.fire:
        _fire(canvas, p, a);
      case WeaponElement.ice:
        _ice(canvas, p, a);
      case WeaponElement.holy:
        _holy(canvas, p, a);
      case WeaponElement.iron:
        _steel(canvas, p, a);
    }
  }

  void _fire(Canvas c, double p, double a) {
    final r = 16 + 40 * Curves.out(p);
    _f.color = Color.fromRGBO(255, 90, 31, 0.55 * a);
    c.drawCircle(Offset(0, -18), r, _f);
    _f.color = Color.fromRGBO(255, 170, 50, 0.8 * a);
    c.drawCircle(Offset(0, -18), r * 0.68, _f);
    _f.color = Color.fromRGBO(255, 240, 170, a);
    c.drawCircle(Offset(0, -18), r * 0.36 * a, _f);
    for (var i = 0; i < 10; i++) {
      final ang = _n(i) * math.pi * 2;
      final d = (20 + _n(i + 20) * 50) * p;
      final rise = 60 * p * _n(i + 40);
      _f.color = Color.fromRGBO(255, 200, 80, a);
      c.drawCircle(
          Offset(math.cos(ang) * d, -18 + math.sin(ang) * d * 0.6 - rise),
          2.6 * a + 0.6,
          _f);
    }
    _l
      ..strokeWidth = 3
      ..color = Color.fromRGBO(60, 30, 20, 0.5 * a);
    c.drawCircle(Offset(0, -18), r * 1.15, _l);
  }

  void _ice(Canvas c, double p, double a) {
    final grow = Curves.out((p * 3).clamp(0.0, 1.0));
    final fade = p < 0.6 ? 1.0 : (1 - (p - 0.6) / 0.4);
    _f.color = Color.fromRGBO(190, 240, 255, 0.25 * fade);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 70, height: 26), _f);
    for (var i = 0; i < 6; i++) {
      final x = (i - 2.5) * 10 + (_n(i) - 0.5) * 6;
      final h = (26 + _n(i + 9) * 34) * grow;
      final lean = (i - 2.5) * 3.0;
      final w = 5 + _n(i + 3) * 4;
      _path
        ..reset()
        ..moveTo(x - w, 0)
        ..lineTo(x + lean, -h)
        ..lineTo(x + w, 0)
        ..close();
      _f.color = Color.fromRGBO(150, 220, 255, 0.9 * fade);
      c.drawPath(_path, _f);
      _path
        ..reset()
        ..moveTo(x - w * 0.2, 0)
        ..lineTo(x + lean, -h)
        ..lineTo(x + w, 0)
        ..close();
      _f.color = Color.fromRGBO(235, 250, 255, 0.95 * fade);
      c.drawPath(_path, _f);
    }
    for (var i = 0; i < 6; i++) {
      final ang = _n(i + 30) * math.pi * 2;
      final d = 14 + 40 * p;
      _l
        ..strokeWidth = 1.5
        ..color = Color.fromRGBO(255, 255, 255, a);
      final o = Offset(math.cos(ang) * d, -20 + math.sin(ang) * d * 0.7);
      c.drawLine(o.translate(-3, 0), o.translate(3, 0), _l);
      c.drawLine(o.translate(0, -3), o.translate(0, 3), _l);
    }
  }

  void _lightning(Canvas c, double p, double a) {
    final frame = (_t * 40).floor();
    for (var k = 0; k < 2; k++) {
      _path
        ..reset()
        ..moveTo((_n(frame + k * 5) - 0.5) * 60, -520);
      for (var s = 1; s <= 9; s++) {
        final y = -520 + 520 * s / 9;
        final x = s == 9 ? 0.0 : (_n(frame * 3 + s + k * 11) - 0.5) * 46;
        _path.lineTo(x, y);
      }
      _l
        ..strokeWidth = 14
        ..color = Color.fromRGBO(150, 190, 255, 0.28 * a);
      c.drawPath(_path, _l);
      _l
        ..strokeWidth = 3.5
        ..color = Color.fromRGBO(255, 255, 230, a);
      c.drawPath(_path, _l);
    }
    _f.color = Color.fromRGBO(255, 250, 200, 0.75 * a);
    c.drawOval(
        Rect.fromCenter(
            center: Offset.zero, width: 50 + 60 * p, height: 18 + 22 * p),
        _f);
    for (var i = 0; i < 6; i++) {
      final ang = _n(i + 50) * math.pi * 2;
      final d0 = 10 + 30 * p, d1 = d0 + 12;
      _l
        ..strokeWidth = 2
        ..color = Color.fromRGBO(255, 242, 122, a);
      c.drawLine(
          Offset(math.cos(ang) * d0, math.sin(ang) * d0 * 0.6 - 10),
          Offset(math.cos(ang) * d1, math.sin(ang) * d1 * 0.6 - 10),
          _l);
    }
  }

  void _holy(Canvas c, double p, double a) {
    final w = 34 * (1 - p * 0.5);
    for (var i = 0; i < 3; i++) {
      final ww = w * (1 - i * 0.3);
      _f.color = Color.fromRGBO(255, 246, 200, (0.22 + i * 0.22) * a);
      c.drawRect(Rect.fromLTWH(-ww / 2, -480, ww, 480), _f);
    }
    _l
      ..strokeWidth = 4
      ..color = Color.fromRGBO(255, 240, 170, a);
    c.drawOval(
        Rect.fromCenter(
            center: Offset.zero, width: 40 + 90 * p, height: 14 + 32 * p),
        _l);
    for (var i = 0; i < 8; i++) {
      final x = (_n(i) - 0.5) * 50;
      final y = -(_n(i + 8) * 40) - 150 * p * (0.5 + _n(i + 16));
      _f.color = Color.fromRGBO(255, 255, 240, a);
      c.drawCircle(Offset(x, y), 2.2 * a + 0.5, _f);
    }
  }

  void _steel(Canvas c, double p, double a) {
    final len = 26 + 34 * Curves.out(p);
    _l
      ..strokeWidth = 12 * a + 1
      ..color = color.withValues(alpha: 0.3 * a);
    c.drawLine(Offset(-len, -22 - len * 0.6), Offset(len, -22 + len * 0.6), _l);
    c.drawLine(Offset(len, -22 - len * 0.6), Offset(-len, -22 + len * 0.6), _l);
    _l
      ..strokeWidth = 4 * a + 0.5
      ..color = Color.fromRGBO(255, 255, 255, a);
    c.drawLine(Offset(-len, -22 - len * 0.6), Offset(len, -22 + len * 0.6), _l);
    c.drawLine(Offset(len, -22 - len * 0.6), Offset(-len, -22 + len * 0.6), _l);
  }
}

/// Tiny easing helpers (avoids importing Flutter animation into the game).
class Curves {
  static double out(double t) => 1 - (1 - t) * (1 - t);
}
