import 'dart:math' as math;
import 'dart:ui';

import '../../data/configs/weapon_config.dart';
import 'weapon_painter.dart';

enum HeadKind { knight, skeleton, goblin, orc, demon, shadow }

/// Look of a humanoid character. Drawn procedurally (no sprite sheets yet).
class HumanoidStyle {
  const HumanoidStyle({
    required this.head,
    required this.skin,
    required this.torso,
    required this.trim,
    required this.legs,
    this.cape,
    this.shield = false,
    this.helm = const Color(0xFFC3CEDD),
    this.horns = false,
    this.scale = 1,
    this.weaponLength = 30,
    this.weaponColor = const Color(0xFFDFE8F5),
  });

  final HeadKind head;
  final Color skin;
  final Color torso;
  final Color trim;
  final Color legs;
  final Color? cape;
  final bool shield;
  final Color helm;
  final bool horns;
  final double scale;
  final double weaponLength;
  final Color weaponColor;

  double get height => 62 * scale;
}

/// Draws an animated humanoid with its feet at the canvas origin.
/// One instance per character; paints are reused across frames.
class HumanoidPainter {
  final Paint _p = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Path _path = Path();
  final WeaponPainter _weaponPainter = WeaponPainter();

  static const _flashColor = Color(0xFFFFFFFF);
  static const _steelDark = Color(0xFF7F8CA3);
  static const _dark = Color(0xFF1B1622);

  void paint(
    Canvas c,
    HumanoidStyle s, {
    required double facing,
    required double walk,
    required bool moving,
    required double weaponAngle,
    bool flash = false,
    WeaponDef? weapon,
    double time = 0,
  }) {
    Color col(Color x) => flash ? _flashColor : x;
    final fx = math.cos(facing), fy = math.sin(facing);
    final flip = fx < 0 ? -1.0 : 1.0;
    final sw = moving ? math.sin(walk) : 0.0;
    final bob = moving
        ? math.sin(walk * 2).abs() * 1.8
        : math.sin(walk * 0.35) * 0.7;
    final away = fy < -0.35; // walking up-screen: we see the back

    c.save();
    c.scale(s.scale);

    // Ground shadow.
    _p.color = const Color(0x66000000);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 30, height: 10), _p);

    if (s.cape != null && !away) _cape(c, col(s.cape!), bob, sw, flip);

    // Legs + boots.
    final liftL = math.max(0.0, sw) * 5, liftR = math.max(0.0, -sw) * 5;
    _leg(c, -7 + sw * 1.5 * fx, liftL, bob, col(s.legs), col(s.trim));
    _leg(c, 2 - sw * 1.5 * fx, liftR, bob, col(s.legs), col(s.trim));

    // Off-hand arm (behind torso edge).
    final sy = -39.0 - bob;
    _l
      ..strokeWidth = 6
      ..color = col(s.torso);
    final offA = math.pi / 2 + sw * 0.6;
    final offShoulder = Offset(-flip * 11, sy);
    final offHand = offShoulder + Offset(math.cos(offA), math.sin(offA)) * 13;
    c.drawLine(offShoulder, offHand, _l);
    _p.color = col(s.skin);
    c.drawCircle(offHand, 3, _p);

    // Torso.
    _p.color = col(s.torso);
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(-10, -43 - bob, 20, 25), const Radius.circular(6)),
        _p);
    if (!flash) {
      // Shaded right side + outline give the body some volume.
      _p.color = const Color(0x26000000);
      c.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(2, -43 - bob, 8, 25),
              topRight: const Radius.circular(6),
              bottomRight: const Radius.circular(6)),
          _p);
      _l
        ..strokeWidth = 1.2
        ..color = const Color(0x66000000);
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(-10, -43 - bob, 20, 25),
              const Radius.circular(6)),
          _l);
    }
    _p.color = col(s.trim);
    c.drawRect(Rect.fromLTWH(-10, -24 - bob, 20, 3.5), _p); // belt
    if (s.head == HeadKind.skeleton) {
      _l
        ..strokeWidth = 2
        ..color = col(s.trim);
      for (var i = 0; i < 3; i++) {
        final y = -39.0 - bob + i * 4.5;
        c.drawLine(Offset(-6, y), Offset(6, y), _l);
      }
      c.drawLine(Offset(0, -41 - bob), Offset(0, -27 - bob), _l);
    } else if (s.head == HeadKind.knight && !away) {
      // Chest emblem.
      c.drawRect(Rect.fromLTWH(-1.5, -39 - bob, 3, 11), _p);
      c.drawRect(Rect.fromLTWH(-5, -36 - bob, 10, 3), _p);
    }

    if (s.shield) {
      final sc = offHand + Offset(-flip * 2, -2);
      _p.color = col(_steelDark);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: sc, width: 13, height: 17),
              const Radius.circular(5)),
          _p);
      _p.color = col(s.trim);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: sc, width: 8, height: 12),
              const Radius.circular(3)),
          _p);
    }

    _head(c, s, col, fx, bob, away);
    if (!flash) {
      final hc = Offset(0, -52 - bob);
      _p.color = const Color(0x22000000);
      c.drawArc(Rect.fromCircle(center: hc, radius: 9), -0.5, 2.1, false, _p);
      _l
        ..strokeWidth = 1.2
        ..color = const Color(0x66000000);
      c.drawCircle(hc, s.head == HeadKind.orc ? 10.4 : 9.6, _l);
    }
    if (s.cape != null && away) _cape(c, col(s.cape!), bob, sw, flip);

    // Weapon arm + weapon (on top).
    final shoulder = Offset(flip * 11, sy);
    final hand = shoulder +
        Offset(math.cos(weaponAngle), math.sin(weaponAngle)) * 10;
    _l
      ..strokeWidth = 6
      ..color = col(s.torso);
    c.drawLine(shoulder, hand, _l);
    if (weapon != null) {
      c.save();
      c.translate(hand.dx, hand.dy);
      c.rotate(weaponAngle);
      _weaponPainter.paint(c, weapon, time, flash: flash);
      c.restore();
    } else {
      _weapon(c, hand, weaponAngle, s.weaponLength, col(s.weaponColor),
          col(s.trim));
    }
    _p.color = col(s.skin);
    c.drawCircle(hand, 3.2, _p);

    c.restore();
  }

  void _leg(Canvas c, double x, double lift, double bob, Color leg, Color boot) {
    _p.color = leg;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTRB(x, -21 - bob, x + 6, -3 - lift),
            const Radius.circular(2)),
        _p);
    _p.color = boot;
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(x - 1, -6 - lift, x + 7, -lift),
            const Radius.circular(2)),
        _p);
  }

  void _cape(Canvas c, Color color, double bob, double sw, double flip) {
    _path
      ..reset()
      ..moveTo(-9, -42 - bob)
      ..lineTo(9, -42 - bob)
      ..lineTo(12 - flip * 5 + sw * 3, -8)
      ..quadraticBezierTo(-flip * 5, -4 + sw * 2, -12 - flip * 5 + sw * 3, -8)
      ..close();
    _p.color = color;
    c.drawPath(_path, _p);
  }

  void _head(Canvas c, HumanoidStyle s, Color Function(Color) col, double fx,
      double bob, bool away) {
    final hc = Offset(0, -52 - bob);
    final ex = fx * 3;
    switch (s.head) {
      case HeadKind.knight:
        _p.color = col(s.skin);
        c.drawCircle(hc, 9, _p);
        _p.color = col(s.helm);
        if (away) {
          c.drawCircle(hc, 10, _p);
        } else {
          c.drawArc(Rect.fromCircle(center: hc, radius: 10.5), math.pi,
              math.pi, true, _p);
          c.drawRect(Rect.fromLTWH(-10.5, -53 - bob, 21, 3), _p);
          // Cheek guards.
          c.drawRect(Rect.fromLTWH(-10.5, -52 - bob, 3, 8), _p);
          c.drawRect(Rect.fromLTWH(7.5, -52 - bob, 3, 8), _p);
          _p.color = _dark;
          c.drawCircle(hc + Offset(ex - 3.2, 2.5), 1.3, _p);
          c.drawCircle(hc + Offset(ex + 3.2, 2.5), 1.3, _p);
        }
        if (s.horns) {
          _l
            ..strokeWidth = 3
            ..color = col(const Color(0xFFEDE6D0));
          for (final sx in const [-1.0, 1.0]) {
            _path
              ..reset()
              ..moveTo(sx * 9, -58 - bob)
              ..quadraticBezierTo(sx * 18, -60 - bob, sx * 17, -70 - bob);
            c.drawPath(_path, _l);
          }
        }
        // Plume.
        _p.color = col(s.cape ?? s.trim);
        _path
          ..reset()
          ..moveTo(-2, -62 - bob)
          ..quadraticBezierTo(-fx * 9 - 2, -74 - bob, -fx * 8, -60 - bob)
          ..lineTo(2, -61 - bob)
          ..close();
        c.drawPath(_path, _p);
      case HeadKind.skeleton:
        _p.color = col(s.skin);
        c.drawCircle(hc, 9, _p);
        c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(-5, -47 - bob, 10, 6),
                const Radius.circular(2)),
            _p);
        if (!away) {
          _p.color = _dark;
          c.drawCircle(hc + Offset(ex - 3.4, 0), 2.4, _p);
          c.drawCircle(hc + Offset(ex + 3.4, 0), 2.4, _p);
          c.drawRect(Rect.fromLTWH(ex - 0.7, -49 - bob, 1.4, 2.5), _p);
          _l
            ..strokeWidth = 1
            ..color = _dark;
          for (var i = -1; i <= 1; i++) {
            c.drawLine(Offset(ex + i * 2.5, -45 - bob),
                Offset(ex + i * 2.5, -42 - bob), _l);
          }
          _p.color = const Color(0xFFFF4040);
          c.drawCircle(hc + Offset(ex - 3.4, 0), 0.9, _p);
          c.drawCircle(hc + Offset(ex + 3.4, 0), 0.9, _p);
        }
      case HeadKind.goblin:
        _p.color = col(s.skin);
        for (final sx in const [-1.0, 1.0]) {
          _path
            ..reset()
            ..moveTo(sx * 7, -55 - bob)
            ..lineTo(sx * 18, -59 - bob)
            ..lineTo(sx * 8, -49 - bob)
            ..close();
          c.drawPath(_path, _p);
        }
        c.drawCircle(hc, 9, _p);
        if (!away) {
          _p.color = const Color(0xFFFFE04A);
          c.drawCircle(hc + Offset(ex - 3.4, -0.5), 2.2, _p);
          c.drawCircle(hc + Offset(ex + 3.4, -0.5), 2.2, _p);
          _p.color = _dark;
          c.drawCircle(hc + Offset(ex - 3.4, -0.5), 0.9, _p);
          c.drawCircle(hc + Offset(ex + 3.4, -0.5), 0.9, _p);
          _l
            ..strokeWidth = 1.2
            ..color = _dark;
          c.drawLine(hc + Offset(ex - 3, 4.5), hc + Offset(ex + 3, 4.5), _l);
        }
      case HeadKind.demon:
        // Curved black horns, glowing eyes, fanged grin.
        _l
          ..strokeWidth = 3.5
          ..color = col(const Color(0xFF1A0E0E));
        for (final sx in const [-1.0, 1.0]) {
          _path
            ..reset()
            ..moveTo(sx * 6, -59 - bob)
            ..quadraticBezierTo(sx * 17, -62 - bob, sx * 13, -73 - bob);
          c.drawPath(_path, _l);
        }
        _p.color = col(s.skin);
        c.drawCircle(hc, 9.5, _p);
        if (!away) {
          _p.color = const Color(0xFFFFE04A);
          c.drawCircle(hc + Offset(ex - 3.5, -0.5), 2, _p);
          c.drawCircle(hc + Offset(ex + 3.5, -0.5), 2, _p);
          _p.color = const Color(0xFFFFFFFF);
          for (final sx in const [-1.0, 1.0]) {
            _path
              ..reset()
              ..moveTo(ex + sx * 3.5, -48 - bob)
              ..lineTo(ex + sx * 2.5, -44.5 - bob)
              ..lineTo(ex + sx * 1.5, -48 - bob)
              ..close();
            c.drawPath(_path, _p);
          }
        }
      case HeadKind.shadow:
        // Hooded void with burning eyes.
        _p.color = col(s.skin);
        _path
          ..reset()
          ..moveTo(-10, -44 - bob)
          ..quadraticBezierTo(-13, -66 - bob, 0, -67 - bob)
          ..quadraticBezierTo(13, -66 - bob, 10, -44 - bob)
          ..close();
        c.drawPath(_path, _p);
        if (!away) {
          _p.color = col(const Color(0xFF0A0714));
          c.drawOval(
              Rect.fromCenter(center: hc.translate(ex * 0.5, 1), width: 14, height: 13),
              _p);
          _p.color = col(s.trim);
          c.drawCircle(hc + Offset(ex - 3, 0), 2.6, _p);
          c.drawCircle(hc + Offset(ex + 3, 0), 2.6, _p);
          _p.color = const Color(0xFFFFFFFF);
          c.drawCircle(hc + Offset(ex - 3, 0), 1.1, _p);
          c.drawCircle(hc + Offset(ex + 3, 0), 1.1, _p);
        }
      case HeadKind.orc:
        _p.color = col(s.skin);
        c.drawCircle(hc, 10, _p);
        c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(-7, -50 - bob, 14, 8),
                const Radius.circular(3)),
            _p);
        // Iron cap.
        _p.color = col(_steelDark);
        c.drawArc(Rect.fromCircle(center: hc, radius: 10.5), math.pi, math.pi,
            true, _p);
        if (!away) {
          _p.color = const Color(0xFFFF3B3B);
          c.drawCircle(hc + Offset(ex - 3.6, 1.5), 1.6, _p);
          c.drawCircle(hc + Offset(ex + 3.6, 1.5), 1.6, _p);
          _p.color = const Color(0xFFF6F1E0);
          for (final sx in const [-1.0, 1.0]) {
            _path
              ..reset()
              ..moveTo(ex + sx * 5, -44 - bob)
              ..lineTo(ex + sx * 3.5, -49.5 - bob)
              ..lineTo(ex + sx * 2.2, -44 - bob)
              ..close();
            c.drawPath(_path, _p);
          }
        }
    }
  }

  void _weapon(Canvas c, Offset hand, double angle, double length, Color blade,
      Color hilt) {
    c.save();
    c.translate(hand.dx, hand.dy);
    c.rotate(angle);
    _p.color = hilt;
    c.drawRect(const Rect.fromLTWH(-5, -1.6, 8, 3.2), _p);
    c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(2.5, -6, 3, 12),
            const Radius.circular(1.5)),
        _p);
    _path
      ..reset()
      ..moveTo(5.5, -2.6)
      ..lineTo(length - 5, -2.6)
      ..lineTo(length, 0)
      ..lineTo(length - 5, 2.6)
      ..lineTo(5.5, 2.6)
      ..close();
    _p.color = blade;
    c.drawPath(_path, _p);
    _l
      ..strokeWidth = 1
      ..color = const Color(0x66FFFFFF);
    c.drawLine(const Offset(7, -0.8), Offset(length - 6, -0.8), _l);
    c.restore();
  }
}
