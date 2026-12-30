import 'dart:math' as math;
import 'dart:ui';

import '../../data/configs/weapon_config.dart';
import 'weapon_painter.dart';

part 'creature_painter.dart';

/// Head / body kind. Wolf onwards are creatures, not humanoids.
enum HeadKind {
  knight,
  skeleton,
  goblin,
  orc,
  demon,
  shadow,
  mummy,
  yeti,
  wolf,
  bat,
  slime,
  golem,
  spider,
  scorpion,
  mushroom,
  ghost,
}

/// What an enemy holds (the player draws a real [WeaponDef] instead).
enum HeldKind { blade, bow, staff, none }

/// Look of a character. Drawn procedurally (no sprite sheets).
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
    this.held = HeldKind.blade,
    this.robe = false,
    this.hat = false,
    this.wings = false,
    this.quiver = false,
    this.pauldrons = false,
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
  final HeldKind held;
  final bool robe;
  final bool hat;
  final bool wings;
  final bool quiver;
  final bool pauldrons;

  double get height =>
      scale *
      switch (head) {
        HeadKind.wolf => 40,
        HeadKind.bat => 54,
        HeadKind.slime => 32,
        HeadKind.golem => 70,
        HeadKind.spider => 32,
        HeadKind.scorpion => 48,
        HeadKind.mushroom => 56,
        HeadKind.ghost => 66,
        _ => hat ? 78 : 66,
      };
}

/// Draws an animated character with its feet at the canvas origin, in a
/// bold-outline cartoon style. One instance per character; paints are reused.
class HumanoidPainter {
  final Paint _p = Paint();
  final Paint _o = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.7
    ..strokeJoin = StrokeJoin.round
    ..color = _ink;
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Path _path = Path();
  final WeaponPainter _weaponPainter = WeaponPainter();
  bool _flash = false;

  static const _ink = Color(0xFF17111F);
  static const _white = Color(0xFFFFFFFF);
  static const _gold = Color(0xFFFFD35A);
  static const _steel = Color(0xFF9AA8BF);
  static const _wood = Color(0xFF7A4E28);

  Color _c(Color x) => _flash ? _white : x;
  Color _shade(Color x) => _c(Color.lerp(x, const Color(0xFF120A24), 0.32)!);
  Color _light(Color x) => _c(Color.lerp(x, _white, 0.34)!);

  // ---- outlined primitives -------------------------------------------------

  void _oval(Canvas c, Rect r, Color color) {
    _p.color = color;
    c.drawOval(r, _p);
    c.drawOval(r, _o);
  }

  void _circle(Canvas c, double x, double y, double r, Color color) =>
      _oval(c, Rect.fromCircle(center: Offset(x, y), radius: r), color);

  void _box(Canvas c, Rect r, double radius, Color color) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
    _p.color = color;
    c.drawRRect(rr, _p);
    c.drawRRect(rr, _o);
  }

  /// Fills and outlines the current [_path].
  void _shape(Canvas c, Color color) {
    _p.color = color;
    c.drawPath(_path, _p);
    c.drawPath(_path, _o);
  }

  void _tri(Canvas c, double x1, double y1, double x2, double y2, double x3,
      double y3, Color color) {
    _path
      ..reset()
      ..moveTo(x1, y1)
      ..lineTo(x2, y2)
      ..lineTo(x3, y3)
      ..close();
    _shape(c, color);
  }

  void _dot(Canvas c, double x, double y, double r, Color color) {
    _p.color = color;
    c.drawCircle(Offset(x, y), r, _p);
  }

  /// Arm or limb: dark outline line with the colour on top.
  void _limb(Canvas c, Offset a, Offset b, double w, Color color) {
    _l
      ..strokeWidth = w + 3
      ..color = _ink;
    c.drawLine(a, b, _l);
    _l
      ..strokeWidth = w
      ..color = color;
    c.drawLine(a, b, _l);
  }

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
    _flash = flash;
    final fx = math.cos(facing), fy = math.sin(facing);
    final flip = fx < 0 ? -1.0 : 1.0;
    final sw = moving ? math.sin(walk) : 0.0;
    final bob = moving
        ? math.sin(walk * 2).abs() * 2.2
        : math.sin(walk * 0.9) * 0.9;
    final away = fy < -0.35; // walking up-screen: we see the back

    c.save();
    c.scale(s.scale);

    // Ground shadow.
    _p.color = const Color(0x66000000);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 11), _p);

    switch (s.head) {
      case HeadKind.wolf:
        _wolf(c, s, flip, walk, moving);
      case HeadKind.bat:
        _bat(c, s, walk);
      case HeadKind.slime:
        _slime(c, s, walk, fx);
      case HeadKind.golem:
        _golem(c, s, walk, moving, fx);
      case HeadKind.spider:
        _spider(c, s, walk, moving, flip);
      case HeadKind.scorpion:
        _scorpion(c, s, walk, moving, flip);
      case HeadKind.mushroom:
        _mushroom(c, s, walk, moving, fx);
      case HeadKind.ghost:
        _ghost(c, s, walk, fx);
      default:
        _humanoid(c, s,
            fx: fx,
            flip: flip,
            sw: sw,
            bob: bob,
            away: away,
            walk: walk,
            weaponAngle: weaponAngle,
            weapon: weapon,
            time: time);
    }
    c.restore();
  }

  void _humanoid(
    Canvas c,
    HumanoidStyle s, {
    required double fx,
    required double flip,
    required double sw,
    required double bob,
    required bool away,
    required double walk,
    required double weaponAngle,
    required WeaponDef? weapon,
    required double time,
  }) {
    final sy = -36.0 - bob;
    if (s.wings) _wings(c, s, bob, walk);
    if (s.cape != null && !away) _cape(c, s, bob, sw, flip);
    if (s.quiver && !away) _quiver(c, -flip * 10, bob);

    // Legs and boots (hidden under a robe).
    if (!s.robe) {
      final liftL = math.max(0.0, sw) * 5, liftR = math.max(0.0, -sw) * 5;
      _leg(c, -8 + sw * 1.8 * fx, liftL, bob, s);
      _leg(c, 1 - sw * 1.8 * fx, liftR, bob, s);
    }

    // Off-hand arm.
    final offA = math.pi / 2 + sw * 0.6 - flip * 0.25;
    final offShoulder = Offset(-flip * 10, sy);
    final offHand = offShoulder + Offset(math.cos(offA), math.sin(offA)) * 13;
    _limb(c, offShoulder, offHand, 5.5, _shade(s.torso));
    _circle(c, offHand.dx, offHand.dy, 3.2, _c(s.skin));

    _torso(c, s, bob, away, sw);

    if (s.pauldrons) {
      for (final sx in const [-1.0, 1.0]) {
        if (s.head == HeadKind.orc) {
          _tri(c, sx * 9, -40 - bob, sx * 19, -48 - bob, sx * 15, -36 - bob,
              _c(const Color(0xFFE9E2CC)));
        }
        _circle(c, sx * 11, -38 - bob, 5.6, _c(s.trim));
        _dot(c, sx * 11 - 1.6, -39.8 - bob, 1.7, _light(s.trim));
      }
    }

    if (s.shield) _shield(c, s, offHand + Offset(-flip * 2, -3));

    _head(c, s, fx, bob, away);
    if (s.hat) _wizardHat(c, s, bob, flip, walk);
    if (s.cape != null && away) _cape(c, s, bob, sw, flip);
    if (s.quiver && away) _quiver(c, flip * 4, bob);

    // Weapon arm + weapon on top.
    final shoulder = Offset(flip * 10, sy);
    final hand = shoulder +
        Offset(math.cos(weaponAngle), math.sin(weaponAngle)) * 11;
    _limb(c, shoulder, hand, 5.5, _c(s.torso));
    c.save();
    c.translate(hand.dx, hand.dy);
    if (weapon != null) {
      c.rotate(weaponAngle);
      _weaponPainter.paint(c, weapon, time, flash: _flash);
    } else {
      _held(c, s, weaponAngle, walk);
    }
    c.restore();
    _circle(c, hand.dx, hand.dy, 3.4, _c(s.skin));
  }

  void _leg(Canvas c, double x, double lift, double bob, HumanoidStyle s) {
    _box(c, Rect.fromLTRB(x, -20 - bob, x + 7, -3 - lift), 2.5, _c(s.legs));
    final boot = s.head == HeadKind.knight ? s.trim : s.legs;
    _box(c, Rect.fromLTRB(x - 1.5, -7 - lift, x + 8.5, 0.5 - lift), 3,
        _shade(boot));
    _dot(c, x + 1.5, -5 - lift, 1.2, _light(boot));
  }

  void _torso(
      Canvas c, HumanoidStyle s, double bob, bool away, double sw) {
    final top = -42.0 - bob;
    if (s.robe) {
      _path
        ..reset()
        ..moveTo(-9, top)
        ..lineTo(9, top)
        ..lineTo(14 + sw * 1.5, -2)
        ..quadraticBezierTo(0, 2, -14 + sw * 1.5, -2)
        ..close();
      _shape(c, _c(s.torso));
      _l
        ..strokeWidth = 2.4
        ..color = _c(s.trim);
      c.drawLine(Offset(0, top + 4), Offset(sw, -3), _l);
      c.drawLine(Offset(-12 + sw, -5), Offset(12 + sw, -5), _l);
    } else {
      _box(c, Rect.fromLTWH(-11, top, 22, 24), 8, _c(s.torso));
    }
    // Volume: dark right side, light stripe on the left.
    if (!_flash) {
      _p.color = const Color(0x38000000);
      c.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(3, top + 2, 7, 20),
              topRight: const Radius.circular(6),
              bottomRight: const Radius.circular(6)),
          _p);
      _p.color = const Color(0x40FFFFFF);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-8, top + 3, 3.5, 13), const Radius.circular(2)),
          _p);
    }
    if (s.head == HeadKind.skeleton && !s.robe) {
      _l
        ..strokeWidth = 2
        ..color = _c(s.trim);
      for (var i = 0; i < 3; i++) {
        final y = top + 5 + i * 4.5;
        c.drawArc(Rect.fromLTWH(-7, y - 3, 14, 6), 0.2, 2.7, false, _l);
      }
      c.drawLine(Offset(0, top + 2), Offset(0, top + 18), _l);
    } else if (s.head == HeadKind.knight && !away) {
      // Chest plate with a gem.
      _path
        ..reset()
        ..moveTo(-7, top + 4)
        ..lineTo(7, top + 4)
        ..lineTo(0, top + 16)
        ..close();
      _shape(c, _c(s.trim));
      _dot(c, 0, top + 8, 2.4, _c(_gold));
      _dot(c, -0.7, top + 7.3, 0.8, _white);
    }
    // Belt and buckle.
    _box(c, Rect.fromLTWH(-11, -23 - bob, 22, 5), 2, _shade(s.trim));
    _box(c, Rect.fromLTWH(-3, -23.5 - bob, 6, 6), 1.5, _c(_gold));
  }

  void _shield(Canvas c, HumanoidStyle s, Offset at) {
    final x = at.dx, y = at.dy;
    _path
      ..reset()
      ..moveTo(x - 8, y - 10)
      ..lineTo(x + 8, y - 10)
      ..quadraticBezierTo(x + 8, y + 6, x, y + 12)
      ..quadraticBezierTo(x - 8, y + 6, x - 8, y - 10)
      ..close();
    _shape(c, _c(_steel));
    _path
      ..reset()
      ..moveTo(x - 5, y - 7)
      ..lineTo(x + 5, y - 7)
      ..quadraticBezierTo(x + 5, y + 4, x, y + 8)
      ..quadraticBezierTo(x - 5, y + 4, x - 5, y - 7)
      ..close();
    _shape(c, _c(s.trim));
    _circle(c, x, y - 1, 2.6, _c(_gold));
  }

  void _cape(
      Canvas c, HumanoidStyle s, double bob, double sw, double flip) {
    final color = s.cape!;
    _path
      ..reset()
      ..moveTo(-10, -40 - bob)
      ..lineTo(10, -40 - bob)
      ..lineTo(15 - flip * 6 + sw * 4, -7)
      ..quadraticBezierTo(6 - flip * 6, -2 - sw * 2, -flip * 6, -8)
      ..quadraticBezierTo(
          -7 - flip * 6, -1 + sw * 2, -15 - flip * 6 + sw * 4, -7)
      ..close();
    _shape(c, _c(color));
    _l
      ..strokeWidth = 2
      ..color = _shade(color);
    c.drawLine(Offset(-3, -36 - bob), Offset(-6 - flip * 5 + sw * 2, -10), _l);
    c.drawLine(Offset(4, -36 - bob), Offset(7 - flip * 5 + sw * 2, -10), _l);
  }

  void _wings(Canvas c, HumanoidStyle s, double bob, double walk) {
    final flap = math.sin(walk * 1.6) * 5;
    for (final sx in const [-1.0, 1.0]) {
      _path
        ..reset()
        ..moveTo(sx * 6, -36 - bob)
        ..quadraticBezierTo(sx * 18, -62 - bob - flap, sx * 30, -52 - flap)
        ..quadraticBezierTo(sx * 24, -44 - flap, sx * 27, -32 - flap)
        ..quadraticBezierTo(sx * 19, -36, sx * 18, -24)
        ..quadraticBezierTo(sx * 12, -30, sx * 6, -26 - bob)
        ..close();
      _shape(c, _shade(s.trim == _ink ? s.torso : s.skin));
    }
  }

  void _quiver(Canvas c, double x, double bob) {
    for (var i = -1; i <= 1; i++) {
      _limb(c, Offset(x + i * 2.5, -40 - bob), Offset(x + i * 4, -56 - bob),
          1.4, _c(_wood));
      _tri(c, x + i * 4 - 2.5, -55 - bob, x + i * 4, -61 - bob,
          x + i * 4 + 2.5, -55 - bob, _c(const Color(0xFFE5484D)));
    }
    _box(c, Rect.fromLTWH(x - 5, -46 - bob, 10, 22), 3, _c(_wood));
  }

  void _wizardHat(
      Canvas c, HumanoidStyle s, double bob, double flip, double walk) {
    final tip = math.sin(walk * 1.3) * 2;
    _oval(c, Rect.fromLTWH(-15, -62 - bob, 30, 8), _shade(s.torso));
    _path
      ..reset()
      ..moveTo(-9, -59 - bob)
      ..quadraticBezierTo(-4, -76 - bob, -flip * 9 + tip, -82 - bob)
      ..quadraticBezierTo(3, -74 - bob, 9, -59 - bob)
      ..close();
    _shape(c, _c(s.torso));
    _box(c, Rect.fromLTWH(-9, -64 - bob, 18, 4), 1.5, _c(s.trim));
    _dot(c, -flip * 9 + tip, -82 - bob, 2.6, _light(s.trim));
  }

  /// Enemy weapon, drawn from the hand.
  void _held(Canvas c, HumanoidStyle s, double angle, double walk) {
    switch (s.held) {
      case HeldKind.none:
        return;
      case HeldKind.blade:
        c.rotate(angle);
        final len = s.weaponLength;
        _box(c, const Rect.fromLTWH(-5, -2, 8, 4), 1.5, _c(_wood));
        _box(c, const Rect.fromLTWH(2.5, -6, 3.5, 12), 1.5, _c(s.trim));
        _path
          ..reset()
          ..moveTo(6, -3.2)
          ..lineTo(len - 6, -3.2)
          ..lineTo(len, 0)
          ..lineTo(len - 6, 3.2)
          ..lineTo(6, 3.2)
          ..close();
        _shape(c, _c(s.weaponColor));
        _l
          ..strokeWidth = 1
          ..color = const Color(0x99FFFFFF);
        c.drawLine(const Offset(8, -1.2), Offset(len - 7, -1.2), _l);
      case HeldKind.bow:
        c.rotate(angle);
        _path
          ..reset()
          ..moveTo(2, -15)
          ..quadraticBezierTo(17, 0, 2, 15);
        _l
          ..strokeWidth = 5
          ..color = _ink;
        c.drawPath(_path, _l);
        _l
          ..strokeWidth = 2.8
          ..color = _c(s.weaponColor);
        c.drawPath(_path, _l);
        _l
          ..strokeWidth = 0.9
          ..color = _c(const Color(0xFFEDEDED));
        c.drawLine(const Offset(2, -15), const Offset(2, 15), _l);
        _limb(c, const Offset(0, 0), const Offset(17, 0), 1.2, _c(_wood));
        _tri(c, 16, -3, 22, 0, 16, 3, _c(_steel));
      case HeldKind.staff:
        // Staffs stay upright; the orb glows.
        _limb(c, const Offset(0, 14), const Offset(0, -24), 3, _c(_wood));
        final pulse = 0.5 + 0.5 * math.sin(walk * 2);
        _p.color = s.weaponColor.withValues(alpha: 0.22 + 0.15 * pulse);
        c.drawCircle(const Offset(0, -29), 10 + pulse * 2, _p);
        _circle(c, 0, -29, 5.5, _c(s.weaponColor));
        _dot(c, -1.6, -30.6, 1.6, _white);
    }
  }

  void _eyes(Canvas c, double ex, double y, Color iris, {bool angry = true}) {
    for (final sx in const [-1.0, 1.0]) {
      final x = ex + sx * 4.2;
      _oval(c, Rect.fromCenter(center: Offset(x, y), width: 6, height: 6.6),
          _white);
      _dot(c, x + ex * 0.25, y + 0.4, 2, iris);
      _dot(c, x + ex * 0.25 - 0.6, y - 0.5, 0.75, _white);
      if (angry) {
        _l
          ..strokeWidth = 1.9
          ..color = _ink;
        c.drawLine(Offset(x + sx * 3.6, y - 6), Offset(x - sx * 2.6, y - 3.4),
            _l);
      }
    }
  }

  void _head(
      Canvas c, HumanoidStyle s, double fx, double bob, bool away) {
    final y = -52 - bob;
    final ex = fx * 3;
    switch (s.head) {
      case HeadKind.knight:
        _circle(c, 0, y, 12, _c(s.skin));
        if (away) {
          _circle(c, 0, y, 13, _c(s.helm));
        } else {
          _eyes(c, ex, y + 2, const Color(0xFF2B5C9E), angry: false);
          _path
            ..reset()
            ..moveTo(-13.5, y + 8)
            ..lineTo(-13.5, y - 1)
            ..quadraticBezierTo(-13, y - 15, 0, y - 15)
            ..quadraticBezierTo(13, y - 15, 13.5, y - 1)
            ..lineTo(13.5, y + 8)
            ..lineTo(9, y + 7)
            ..lineTo(9.5, y - 3)
            ..lineTo(-9.5, y - 3)
            ..lineTo(-9, y + 7)
            ..close();
          _shape(c, _c(s.helm));
          _box(c, Rect.fromLTWH(-10.5, y - 5.5, 21, 3.5), 1.5, _c(s.trim));
        }
        _dot(c, -6, y - 10, 2.6, _light(s.helm));
        if (s.horns) {
          for (final sx in const [-1.0, 1.0]) {
            _path
              ..reset()
              ..moveTo(sx * 10, y - 9)
              ..quadraticBezierTo(sx * 23, y - 9, sx * 20, y - 24)
              ..quadraticBezierTo(sx * 17, y - 14, sx * 8, y - 13)
              ..close();
            _shape(c, _c(const Color(0xFFEDE6D0)));
          }
        }
        // Plume.
        _path
          ..reset()
          ..moveTo(-3, y - 14)
          ..quadraticBezierTo(-fx * 6, y - 30, -fx * 17 - 3, y - 19)
          ..quadraticBezierTo(-fx * 7, y - 20, 4, y - 13)
          ..close();
        _shape(c, _c(s.cape ?? s.trim));
      case HeadKind.skeleton:
        _circle(c, 0, y - 1, 11.5, _c(s.skin));
        _box(c, Rect.fromLTWH(-6.5, y + 6, 13, 7), 2.5, _c(s.skin));
        if (!away) {
          for (final sx in const [-1.0, 1.0]) {
            _dot(c, ex + sx * 4.2, y, 3.3, _ink);
            _dot(c, ex + sx * 4.2, y, 1.4, const Color(0xFFFF4B3A));
          }
          _tri(c, ex - 1.5, y + 5, ex, y + 2.5, ex + 1.5, y + 5, _ink);
          _l
            ..strokeWidth = 1
            ..color = _ink;
          for (var i = -1; i <= 1; i++) {
            c.drawLine(
                Offset(ex + i * 3, y + 7.5), Offset(ex + i * 3, y + 12), _l);
          }
        }
        _l
          ..strokeWidth = 1.2
          ..color = _ink;
        c.drawLine(Offset(3, y - 12), Offset(1, y - 7), _l);
        c.drawLine(Offset(1, y - 7), Offset(4, y - 5), _l);
      case HeadKind.goblin:
        for (final sx in const [-1.0, 1.0]) {
          _tri(c, sx * 9, y - 6, sx * 25, y - 11, sx * 10, y + 4, _c(s.skin));
          _p.color = _c(const Color(0xFFE58A8A));
          _path
            ..reset()
            ..moveTo(sx * 12, y - 4)
            ..lineTo(sx * 20, y - 8)
            ..lineTo(sx * 12, y + 1)
            ..close();
          c.drawPath(_path, _p);
        }
        _circle(c, 0, y, 12, _c(s.skin));
        if (!away) {
          _eyes(c, ex, y - 1, const Color(0xFFD9A400));
          _oval(
              c,
              Rect.fromCenter(
                  center: Offset(ex * 1.3, y + 4), width: 5, height: 4),
              _shade(s.skin));
          _path
            ..reset()
            ..moveTo(ex - 5, y + 7)
            ..quadraticBezierTo(ex, y + 11, ex + 5, y + 7)
            ..close();
          _shape(c, _c(const Color(0xFF5A1620)));
          _dot(c, ex - 2.5, y + 7.8, 1, _white);
          _dot(c, ex + 2.5, y + 7.8, 1, _white);
        }
      case HeadKind.demon:
        for (final sx in const [-1.0, 1.0]) {
          _path
            ..reset()
            ..moveTo(sx * 4, y - 9)
            ..quadraticBezierTo(sx * 20, y - 11, sx * 15, y - 27)
            ..quadraticBezierTo(sx * 11, y - 17, sx * 10, y - 6)
            ..close();
          _shape(c, _c(const Color(0xFF2A1414)));
          _tri(c, sx * 10, y - 1, sx * 19, y - 6, sx * 10, y + 5, _c(s.skin));
        }
        _circle(c, 0, y, 12, _c(s.skin));
        if (!away) {
          _eyes(c, ex, y - 1, const Color(0xFFFF8A00));
          _path
            ..reset()
            ..moveTo(ex - 6, y + 6)
            ..quadraticBezierTo(ex, y + 12, ex + 6, y + 6)
            ..close();
          _shape(c, _ink);
          for (final sx in const [-1.0, 1.0]) {
            _p.color = _white;
            _path
              ..reset()
              ..moveTo(ex + sx * 4.5, y + 6.5)
              ..lineTo(ex + sx * 3, y + 10)
              ..lineTo(ex + sx * 1.8, y + 6.5)
              ..close();
            c.drawPath(_path, _p);
          }
        }
      case HeadKind.shadow:
        _path
          ..reset()
          ..moveTo(-14, y + 11)
          ..quadraticBezierTo(-18, y - 16, 0, y - 18)
          ..quadraticBezierTo(18, y - 16, 14, y + 11)
          ..quadraticBezierTo(0, y + 6, -14, y + 11)
          ..close();
        _shape(c, _c(s.skin));
        if (!away) {
          _oval(
              c,
              Rect.fromCenter(
                  center: Offset(ex * 0.5, y), width: 18, height: 17),
              _c(const Color(0xFF07040F)));
          for (final sx in const [-1.0, 1.0]) {
            _dot(c, ex + sx * 4, y - 1, 4.4,
                s.trim.withValues(alpha: 0.35));
            _dot(c, ex + sx * 4, y - 1, 2.5, _c(s.trim));
            _dot(c, ex + sx * 4, y - 1, 1, _white);
          }
        }
      case HeadKind.orc:
        for (final sx in const [-1.0, 1.0]) {
          _tri(c, sx * 10, y - 4, sx * 19, y - 7, sx * 11, y + 4, _c(s.skin));
        }
        _circle(c, 0, y, 12.5, _c(s.skin));
        _box(c, Rect.fromLTWH(-9, y + 2, 18, 11), 4.5, _c(s.skin));
        // Iron cap with a spike.
        _tri(c, -3, y - 12, 0, y - 22, 3, y - 12, _c(_steel));
        _path
          ..reset()
          ..moveTo(-13.5, y - 3)
          ..quadraticBezierTo(-13, y - 15, 0, y - 15)
          ..quadraticBezierTo(13, y - 15, 13.5, y - 3)
          ..close();
        _shape(c, _c(const Color(0xFF6D7789)));
        if (!away) {
          _eyes(c, ex, y + 0.5, const Color(0xFFD42B2B));
          for (final sx in const [-1.0, 1.0]) {
            _tri(c, ex + sx * 6.5, y + 10, ex + sx * 5, y + 2.5, ex + sx * 2.5,
                y + 10, _c(const Color(0xFFF6F1E0)));
          }
          _l
            ..strokeWidth = 1.5
            ..color = _ink;
          c.drawLine(Offset(ex - 3, y + 9.5), Offset(ex + 3, y + 9.5), _l);
        }
      case HeadKind.mummy:
        _circle(c, 0, y, 12, _c(s.skin));
        _l
          ..strokeWidth = 1.4
          ..color = _shade(s.trim);
        for (var i = 0; i < 4; i++) {
          c.drawLine(Offset(-11, y - 8 + i * 5.5), Offset(11, y - 5 + i * 5), _l);
        }
        if (!away) {
          _oval(c, Rect.fromCenter(center: Offset(ex, y), width: 17, height: 7),
              _ink);
          for (final sx in const [-1.0, 1.0]) {
            _dot(c, ex + sx * 4, y, 1.8, const Color(0xFF7CFFB0));
          }
        }
        _limb(c, Offset(10, y + 8), Offset(17, y + 17), 2.4, _c(s.skin));
      case HeadKind.yeti:
        _circle(c, 0, y, 14, _c(s.torso));
        for (var i = -2; i <= 2; i++) {
          _tri(c, i * 5 - 3, y - 11, i * 6, y - 21 + i.abs() * 2, i * 5 + 3,
              y - 11, _c(s.torso));
        }
        if (s.horns) {
          for (final sx in const [-1.0, 1.0]) {
            _tri(c, sx * 9, y - 8, sx * 22, y - 22, sx * 14, y - 1,
                _c(const Color(0xFFBFEFFF)));
          }
        }
        if (!away) {
          _oval(c,
              Rect.fromCenter(center: Offset(ex, y + 2), width: 19, height: 17),
              _c(s.skin));
          _eyes(c, ex, y - 1, const Color(0xFF1F5A8A));
          _box(c, Rect.fromLTWH(ex - 6, y + 6, 12, 5), 2, _ink);
          _dot(c, ex - 3, y + 7, 1.3, _white);
          _dot(c, ex + 3, y + 7, 1.3, _white);
        }
      case HeadKind.wolf:
      case HeadKind.bat:
      case HeadKind.slime:
      case HeadKind.golem:
      case HeadKind.spider:
      case HeadKind.scorpion:
      case HeadKind.mushroom:
      case HeadKind.ghost:
        break;
    }
  }
}
