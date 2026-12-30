import 'dart:math' as math;
import 'dart:ui';

import '../../data/configs/weapon_config.dart';

/// Draws a weapon with its grip at the origin, pointing along +x, plus its
/// animated elemental effects. Shared by the hand, ground drops and the
/// collection screen. No allocations per frame.
class WeaponPainter {
  final Paint _p = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Path _path = Path();

  static const _wood = Color(0xFF6B4423);
  static const _leather = Color(0xFF3B2A1E);
  static const _white = Color(0xFFFFFFFF);

  static double _n(int a, int b) {
    final v = math.sin(a * 12.9898 + b * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  void paint(Canvas c, WeaponDef w, double t, {bool flash = false}) {
    final len = w.type.length;
    final blade = flash ? _white : w.blade;
    final accent = flash ? _white : w.rarity.color;
    final tier = w.rarity.index;
    final headed = w.type == WeaponType.axe ||
        w.type == WeaponType.hammer ||
        w.type == WeaponType.spear ||
        w.type == WeaponType.scythe;
    final fxStart = headed ? len - 15 : 7.0;
    final fxEnd = headed ? len + 2 : len;

    // Aura under the weapon for higher tiers.
    if (tier >= 2) {
      final pulse = 0.5 + 0.5 * math.sin(t * 4);
      _l
        ..strokeWidth = (headed ? 20 : 11) + tier.toDouble() + pulse * 3
        ..color = w.fxColor.withValues(alpha: 0.10 + 0.05 * tier * 0.5);
      c.drawLine(Offset(fxStart, 0), Offset(fxEnd, 0), _l);
    }

    switch (w.type) {
      case WeaponType.sword:
        _sword(c, len, blade, accent, 2.8, 6.5, tier);
      case WeaponType.greatsword:
        _sword(c, len, blade, accent, 4.6, 10, tier, long: true);
      case WeaponType.saber:
        _saber(c, len, blade, accent, tier);
      case WeaponType.axe:
        _axe(c, len, blade, accent, tier);
      case WeaponType.hammer:
        _hammer(c, len, blade, accent, tier);
      case WeaponType.spear:
        _spear(c, len, blade, accent);
      case WeaponType.scythe:
        _scythe(c, len, blade, accent);
      case WeaponType.bow:
        _bow(c, blade, accent, tier);
      case WeaponType.crossbow:
        _crossbow(c, len, blade, accent);
    }

    final half = headed ? 9.0 : (w.type == WeaponType.greatsword ? 4.6 : 3.0);
    if (w.lightning) {
      _lightning(c, fxStart, fxEnd, half, t);
      return;
    }
    switch (w.element) {
      case WeaponElement.iron:
        if (tier >= 1) _shine(c, fxStart, fxEnd, half, t);
      case WeaponElement.fire:
        _fire(c, fxStart, fxEnd, half, t);
      case WeaponElement.ice:
        _ice(c, fxStart, fxEnd, half, t);
      case WeaponElement.holy:
        _holy(c, fxStart, fxEnd, half, t);
    }
  }

  // ---- shapes -------------------------------------------------------------

  void _grip(Canvas c, double from, double to, Color pommel) {
    _p.color = _leather;
    c.drawRect(Rect.fromLTRB(from, -1.8, to, 1.8), _p);
    _p.color = pommel;
    c.drawCircle(Offset(from - 1, 0), 2.4, _p);
  }

  void _sword(Canvas c, double len, Color blade, Color accent, double hw,
      double guard, int tier,
      {bool long = false}) {
    _grip(c, long ? -10 : -6, 3, accent);
    _p.color = accent;
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(2.5, -guard, 3.4, guard * 2),
            const Radius.circular(1.7)),
        _p);
    if (tier >= 3) {
      // Flared cross-guard tips for high tiers.
      c.drawCircle(Offset(4.2, -guard), 2.4, _p);
      c.drawCircle(Offset(4.2, guard), 2.4, _p);
    }
    _path
      ..reset()
      ..moveTo(5.5, -hw)
      ..lineTo(len - 6, -hw)
      ..lineTo(len, 0)
      ..lineTo(len - 6, hw)
      ..lineTo(5.5, hw)
      ..close();
    _p.color = blade;
    c.drawPath(_path, _p);
    _l
      ..strokeWidth = long ? 1.6 : 1
      ..color = const Color(0x55000000);
    c.drawLine(const Offset(8, 0), Offset(len - 8, 0), _l);
    _l
      ..strokeWidth = 1
      ..color = const Color(0x88FFFFFF);
    c.drawLine(Offset(7, -hw + 1), Offset(len - 7, -hw + 1), _l);
    if (tier >= 3) {
      _p.color = _white;
      c.drawCircle(const Offset(4.2, 0), 1.6, _p);
    }
  }

  void _saber(Canvas c, double len, Color blade, Color accent, int tier) {
    _grip(c, -7, 3, accent);
    _p.color = accent;
    c.drawOval(Rect.fromCenter(center: const Offset(4, 0), width: 5, height: 11),
        _p);
    // Broad single-edged blade that widens and hooks up at the tip.
    _path
      ..reset()
      ..moveTo(5.5, -2.4)
      ..lineTo(len - 9, -4.6)
      ..lineTo(len, -8.5)
      ..quadraticBezierTo(len - 1, 2.5, len - 13, 5)
      ..quadraticBezierTo(len * 0.45, 5.2, 5.5, 2.6)
      ..close();
    _p.color = blade;
    c.drawPath(_path, _p);
    _l
      ..strokeWidth = 1.2
      ..color = const Color(0x99FFFFFF);
    _path
      ..reset()
      ..moveTo(8, 2.6)
      ..quadraticBezierTo(len * 0.5, 4.4, len - 12, 4);
    c.drawPath(_path, _l);
    _l.color = const Color(0x55000000);
    c.drawLine(const Offset(8, -1.6), Offset(len - 10, -3.4), _l);
    if (tier >= 2) {
      // Ring on the spine, a classic dao ornament.
      _l
        ..strokeWidth = 1.2
        ..color = accent;
      c.drawCircle(Offset(len - 12, -6.5), 2.2, _l);
    }
  }

  void _shaft(Canvas c, double from, double to) {
    _p.color = _wood;
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(from, -1.7, to, 1.7),
            const Radius.circular(1.5)),
        _p);
    _p.color = _leather;
    c.drawRect(Rect.fromLTRB(from + 2, -1.9, from + 9, 1.9), _p);
  }

  void _axeBit(Canvas c, double len, double s, Color blade) {
    _path
      ..reset()
      ..moveTo(len - 13, s * 1.5)
      ..lineTo(len - 17, s * 13)
      ..quadraticBezierTo(len - 6, s * 20, len + 4, s * 12)
      ..lineTo(len - 2, s * 1.5)
      ..close();
    _p.color = blade;
    c.drawPath(_path, _p);
    _l
      ..strokeWidth = 1.4
      ..color = const Color(0xAAFFFFFF);
    _path
      ..reset()
      ..moveTo(len - 16, s * 13.5)
      ..quadraticBezierTo(len - 6, s * 19, len + 3, s * 12.5);
    c.drawPath(_path, _l);
  }

  void _axe(Canvas c, double len, Color blade, Color accent, int tier) {
    _shaft(c, -7, len + 2);
    _axeBit(c, len, -1, blade);
    if (tier >= 4) _axeBit(c, len, 1, blade); // double-bitted
    _p.color = accent;
    c.drawRect(Rect.fromLTWH(len - 14, -2.6, 13, 5.2), _p);
    c.drawCircle(Offset(len + 3, 0), 2, _p);
  }

  void _hammer(Canvas c, double len, Color blade, Color accent, int tier) {
    _shaft(c, -7, len - 4);
    _p.color = blade;
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(len - 13, -10, 14, 20),
            const Radius.circular(2.5)),
        _p);
    _p.color = const Color(0x33000000);
    c.drawRect(Rect.fromLTWH(len - 13, 2, 14, 8), _p);
    _p.color = accent;
    c.drawRect(Rect.fromLTWH(len - 14, -11, 16, 3), _p);
    c.drawRect(Rect.fromLTWH(len - 14, 8, 16, 3), _p);
    if (tier >= 3) {
      c.drawCircle(Offset(len - 6, 0), 3, _p);
      _p.color = _white;
      c.drawCircle(Offset(len - 6.8, -0.8), 1.1, _p);
    }
  }

  void _spear(Canvas c, double len, Color blade, Color accent) {
    _shaft(c, -9, len - 11);
    _p.color = const Color(0xFFC0303A);
    _path
      ..reset()
      ..moveTo(len - 15, 1.5)
      ..lineTo(len - 22, 7)
      ..lineTo(len - 17, 1.5)
      ..close();
    c.drawPath(_path, _p);
    _path
      ..reset()
      ..moveTo(len - 16, 0)
      ..lineTo(len - 11, -4.2)
      ..lineTo(len, 0)
      ..lineTo(len - 11, 4.2)
      ..close();
    _p.color = blade;
    c.drawPath(_path, _p);
    _l
      ..strokeWidth = 1
      ..color = const Color(0x55000000);
    c.drawLine(Offset(len - 13, 0), Offset(len - 2, 0), _l);
    _p.color = accent;
    c.drawRect(Rect.fromLTWH(len - 17.5, -2.4, 3, 4.8), _p);
  }

  void _scythe(Canvas c, double len, Color blade, Color accent) {
    _shaft(c, -10, len);
    _path
      ..reset()
      ..moveTo(len - 4, -2)
      ..quadraticBezierTo(len + 9, 10, len - 9, 27)
      ..quadraticBezierTo(len - 1, 11, len - 12, 2)
      ..close();
    _p.color = blade;
    c.drawPath(_path, _p);
    _l
      ..strokeWidth = 1.4
      ..color = const Color(0xFF17111F);
    c.drawPath(_path, _l);
    _p.color = accent;
    c.drawCircle(Offset(len - 6, 0), 3.4, _p);
    c.drawCircle(const Offset(-10, 0), 2.6, _p);
  }

  void _bow(Canvas c, Color limb, Color accent, int tier) {
    _path
      ..reset()
      ..moveTo(3, -19)
      ..quadraticBezierTo(8, -15, 12, -9)
      ..quadraticBezierTo(17, 0, 12, 9)
      ..quadraticBezierTo(8, 15, 3, 19);
    _l
      ..strokeWidth = 5.6
      ..color = const Color(0xFF17111F);
    c.drawPath(_path, _l);
    _l
      ..strokeWidth = 3.2
      ..color = limb;
    c.drawPath(_path, _l);
    _l
      ..strokeWidth = 0.9
      ..color = const Color(0xFFF2F2F2);
    c.drawLine(const Offset(3, -19), const Offset(-2, 0), _l);
    c.drawLine(const Offset(-2, 0), const Offset(3, 19), _l);
    _p.color = accent;
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(12, -4.5, 5, 9), const Radius.circular(2)),
        _p);
    if (tier >= 3) {
      c.drawCircle(const Offset(3, -19), 2.6, _p);
      c.drawCircle(const Offset(3, 19), 2.6, _p);
    }
    // Nocked arrow.
    _l
      ..strokeWidth = 1.8
      ..color = _wood;
    c.drawLine(const Offset(-2, 0), const Offset(24, 0), _l);
    _path
      ..reset()
      ..moveTo(23, -3.5)
      ..lineTo(31, 0)
      ..lineTo(23, 3.5)
      ..close();
    _p.color = limb;
    c.drawPath(_path, _p);
  }

  void _crossbow(Canvas c, double len, Color metal, Color accent) {
    _p.color = _wood;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTRB(-8, -3.5, len - 6, 3.5), const Radius.circular(2)),
        _p);
    _path
      ..reset()
      ..moveTo(len - 16, -16)
      ..quadraticBezierTo(len + 2, -8, len - 2, 0)
      ..quadraticBezierTo(len + 2, 8, len - 16, 16);
    _l
      ..strokeWidth = 5.4
      ..color = const Color(0xFF17111F);
    c.drawPath(_path, _l);
    _l
      ..strokeWidth = 3
      ..color = metal;
    c.drawPath(_path, _l);
    _l
      ..strokeWidth = 0.9
      ..color = const Color(0xFFF2F2F2);
    c.drawLine(Offset(len - 16, -16), const Offset(6, 0), _l);
    c.drawLine(const Offset(6, 0), Offset(len - 16, 16), _l);
    _p.color = accent;
    c.drawRect(Rect.fromLTWH(len - 9, -5, 5, 10), _p);
    _path
      ..reset()
      ..moveTo(len - 2, -3)
      ..lineTo(len + 6, 0)
      ..lineTo(len - 2, 3)
      ..close();
    _p.color = metal;
    c.drawPath(_path, _p);
  }

  // ---- elemental effects --------------------------------------------------

  void _shine(Canvas c, double a, double b, double half, double t) {
    final f = (t * 0.55) % 1.6;
    if (f > 1) return;
    final x = a + (b - a) * f;
    _l
      ..strokeWidth = 2.2
      ..color = const Color(0xCCFFFFFF);
    c.drawLine(Offset(x - 2, half), Offset(x + 2, -half), _l);
  }

  void _fire(Canvas c, double a, double b, double half, double t) {
    const n = 7;
    for (var side = -1; side <= 1; side += 2) {
      for (var i = 0; i < n; i++) {
        final x = a + (b - a) * (i + 0.5) / n;
        final ph = t * 10 + i * 1.7 + side;
        final h = (side < 0 ? 8.0 : 5.0) + math.sin(ph) * 3 + _n(i, side) * 3;
        final sway = math.sin(ph * 1.3) * 2.5 - 3;
        _path
          ..reset()
          ..moveTo(x - 3.2, side * half * 0.6)
          ..quadraticBezierTo(x - 1, side * (half + h * 0.5),
              x + sway, side * (half + h))
          ..quadraticBezierTo(
              x + 2, side * (half + h * 0.4), x + 3.2, side * half * 0.6)
          ..close();
        _p.color = const Color(0xDDFF5A1F);
        c.drawPath(_path, _p);
        _path
          ..reset()
          ..moveTo(x - 1.8, side * half * 0.6)
          ..lineTo(x + sway * 0.5, side * (half + h * 0.55))
          ..lineTo(x + 1.8, side * half * 0.6)
          ..close();
        _p.color = const Color(0xEEFFD23F);
        c.drawPath(_path, _p);
      }
    }
    // Rising embers.
    for (var i = 0; i < 5; i++) {
      final f = (t * 0.9 + _n(i, 7)) % 1;
      final x = a + (b - a) * _n(i, 3) - f * 8;
      _p.color = Color.fromRGBO(255, 200, 80, 1 - f);
      c.drawCircle(Offset(x, -half - 6 - f * 16), 1.3 * (1 - f) + 0.4, _p);
    }
  }

  void _ice(Canvas c, double a, double b, double half, double t) {
    _p.color = const Color(0x2ABFEFFF);
    c.drawCircle(Offset((a + b) / 2, 0), (b - a) * 0.5 + half, _p);
    // Crystal spikes growing out of the weapon.
    for (var i = 0; i < 5; i++) {
      final x = a + (b - a) * (i + 0.5) / 5;
      final s = i.isEven ? -1.0 : 1.0;
      final h = 5 + _n(i, 2) * 6;
      _path
        ..reset()
        ..moveTo(x - 2.4, s * half * 0.7)
        ..lineTo(x + 1.5, s * (half + h))
        ..lineTo(x + 2.8, s * half * 0.7)
        ..close();
      _p.color = const Color(0xE6D8F6FF);
      c.drawPath(_path, _p);
      _l
        ..strokeWidth = 0.8
        ..color = const Color(0xFF7FCFF5);
      c.drawLine(Offset(x + 0.4, s * half * 0.8),
          Offset(x + 1.5, s * (half + h)), _l);
    }
    // Twinkling frost motes.
    for (var i = 0; i < 6; i++) {
      final tw = math.sin(t * 5 + i * 2.1);
      if (tw < 0) continue;
      final x = a - 4 + (b - a + 8) * _n(i, 11);
      final y = (_n(i, 5) - 0.5) * (half * 2 + 22);
      final r = 1 + tw * 1.6;
      _l
        ..strokeWidth = 1
        ..color = Color.fromRGBO(255, 255, 255, tw);
      c.drawLine(Offset(x - r, y), Offset(x + r, y), _l);
      c.drawLine(Offset(x, y - r), Offset(x, y + r), _l);
    }
  }

  void _lightning(Canvas c, double a, double b, double half, double t) {
    final frame = (t * 16).floor();
    for (var k = 0; k < 2; k++) {
      _path
        ..reset()
        ..moveTo(a, (_n(frame, k) - 0.5) * half * 2);
      const seg = 6;
      for (var i = 1; i <= seg; i++) {
        final x = a + (b - a) * i / seg;
        final y = (_n(frame + i * 7, k + 3) - 0.5) * (half * 2 + 10);
        _path.lineTo(x, y);
      }
      _l
        ..strokeWidth = 4.5
        ..color = const Color(0x44A8C8FF);
      c.drawPath(_path, _l);
      _l
        ..strokeWidth = 1.4
        ..color = k == 0 ? const Color(0xFFFFFFFF) : const Color(0xFFFFF27A);
      c.drawPath(_path, _l);
    }
    // Occasional stray spark.
    if (_n(frame, 9) > 0.5) {
      final x = a + (b - a) * _n(frame, 4);
      final dy = (_n(frame, 6) > 0.5 ? -1 : 1) * (half + 4);
      _l
        ..strokeWidth = 1.2
        ..color = const Color(0xFFFFF27A);
      c.drawLine(Offset(x, dy), Offset(x + 4, dy * 1.8), _l);
      c.drawLine(Offset(x + 4, dy * 1.8), Offset(x + 2, dy * 2.6), _l);
    }
  }

  void _holy(Canvas c, double a, double b, double half, double t) {
    final pulse = 0.5 + 0.5 * math.sin(t * 3);
    for (var i = 3; i >= 1; i--) {
      _l
        ..strokeWidth = half * 2 + i * 6 + pulse * 3
        ..color = Color.fromRGBO(255, 244, 190, 0.07 + 0.04 * (3 - i));
      c.drawLine(Offset(a, 0), Offset(b, 0), _l);
    }
    // Rotating rays from the head of the weapon.
    final cx = b - (b - a) * 0.25;
    _l
      ..strokeWidth = 1.4
      ..color = Color.fromRGBO(255, 250, 215, 0.55 + 0.3 * pulse);
    for (var i = 0; i < 8; i++) {
      final ang = t * 0.9 + i * math.pi / 4;
      final r0 = half + 5, r1 = half + 11 + (i.isEven ? 5 : 0) + pulse * 2;
      c.drawLine(Offset(cx + math.cos(ang) * r0, math.sin(ang) * r0),
          Offset(cx + math.cos(ang) * r1, math.sin(ang) * r1), _l);
    }
    // Sparkles drifting along the weapon.
    for (var i = 0; i < 5; i++) {
      final f = (t * 0.5 + _n(i, 13)) % 1;
      final x = a + (b - a) * f;
      final y = (_n(i, 17) - 0.5) * (half * 2 + 14);
      final r = 1.2 + math.sin(f * math.pi) * 2;
      _l
        ..strokeWidth = 1.1
        ..color = Color.fromRGBO(255, 255, 255, math.sin(f * math.pi));
      c.drawLine(Offset(x - r, y), Offset(x + r, y), _l);
      c.drawLine(Offset(x, y - r), Offset(x, y + r), _l);
    }
  }
}
