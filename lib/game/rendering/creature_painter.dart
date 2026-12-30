part of 'humanoid_painter.dart';

/// Non-humanoid bodies: wolf, bat, slime and golem.
extension CreaturePainter on HumanoidPainter {
  void _wolf(Canvas c, HumanoidStyle s, double flip, double walk, bool moving) {
    c.save();
    c.scale(flip, 1); // drawn facing right
    final run = moving ? math.sin(walk * 1.4) : 0.0;
    final bob = moving ? run.abs() * 2 : math.sin(walk) * 0.6;
    for (final (x, d) in const [(-13.0, 1.0), (-6.0, -1.0), (8.0, -1.0), (15.0, 1.0)]) {
      _limb(c, Offset(x, -14 - bob), Offset(x + run * d * 6, -2), 4.5,
          _shade(s.legs));
    }
    final wag = math.sin(walk * 1.8) * 4;
    _path
      ..reset()
      ..moveTo(-16, -20 - bob)
      ..quadraticBezierTo(-32, -26 - bob + wag, -30, -36 + wag)
      ..quadraticBezierTo(-22, -28, -14, -15 - bob)
      ..close();
    _shape(c, _c(s.torso));
    _oval(c, Rect.fromLTWH(-19, -27 - bob, 36, 19), _c(s.torso));
    _p.color = _light(s.torso);
    c.drawOval(Rect.fromLTWH(-9, -17 - bob, 22, 8), _p);
    // Head, ears and snout.
    final hy = -28.0 - bob;
    _tri(c, 7, hy - 6, 9, hy - 19, 16, hy - 8, _c(s.torso));
    _tri(c, 17, hy - 8, 24, hy - 18, 24, hy - 4, _c(s.torso));
    _circle(c, 16, hy, 10.5, _c(s.torso));
    _box(c, Rect.fromLTWH(20, hy - 1, 14, 8), 4, _light(s.torso));
    _circle(c, 33, hy + 1, 2.4, HumanoidPainter._ink);
    _tri(c, 25, hy + 6, 27, hy + 11, 29, hy + 6, HumanoidPainter._white);
    _dot(c, 20, hy - 3, 2.8, _c(s.trim));
    _dot(c, 20.6, hy - 3, 1.1, HumanoidPainter._ink);
    c.restore();
  }

  void _bat(Canvas c, HumanoidStyle s, double walk) {
    final hover = -34 + math.sin(walk * 1.3) * 4;
    final flap = math.sin(walk * 3.2) * 12;
    for (final sx in const [-1.0, 1.0]) {
      _path
        ..reset()
        ..moveTo(sx * 7, hover - 2)
        ..quadraticBezierTo(
            sx * 20, hover - 18 - flap, sx * 34, hover - 6 - flap)
        ..quadraticBezierTo(sx * 27, hover - 2 - flap * 0.6, sx * 27, hover + 7)
        ..quadraticBezierTo(sx * 20, hover, sx * 17, hover + 9)
        ..quadraticBezierTo(sx * 13, hover + 2, sx * 7, hover + 6)
        ..close();
      _shape(c, _c(s.torso));
      _tri(c, sx * 4, hover - 8, sx * 10, hover - 21, sx * 11, hover - 5,
          _c(s.skin));
    }
    _circle(c, 0, hover, 11, _c(s.skin));
    for (final sx in const [-1.0, 1.0]) {
      _dot(c, sx * 4.2, hover - 2, 2.8, _c(s.trim));
      _dot(c, sx * 4.2, hover - 2, 1.1, HumanoidPainter._ink);
      _tri(c, sx * 4, hover + 4, sx * 2.6, hover + 10, sx * 1, hover + 4,
          HumanoidPainter._white);
    }
  }

  void _slime(Canvas c, HumanoidStyle s, double walk, double fx) {
    final q = math.sin(walk * 1.5);
    final w = 17 + q * 2.5, h = 27 - q * 3.5;
    _path
      ..reset()
      ..moveTo(-w, -2)
      ..cubicTo(-w - 2, -h * 0.8, -w * 0.6, -h - 3, 0, -h - 4)
      ..cubicTo(w * 0.6, -h - 3, w + 2, -h * 0.8, w, -2)
      ..quadraticBezierTo(0, 5, -w, -2)
      ..close();
    _shape(c, _c(s.skin).withValues(alpha: 0.92));
    _p.color = const Color(0x55000000);
    c.drawOval(Rect.fromLTWH(-w * 0.75, -9, w * 1.5, 8), _p);
    _dot(c, -w * 0.45, -h * 0.75, 3.6, const Color(0xAAFFFFFF));
    _dot(c, -w * 0.2, -h * 0.95, 1.6, const Color(0xAAFFFFFF));
    _eyes(c, fx * 3, -h * 0.52, HumanoidPainter._ink);
  }

  void _golem(
      Canvas c, HumanoidStyle s, double walk, bool moving, double fx) {
    final step = moving ? math.sin(walk) : 0.0;
    final bob = moving ? step.abs() * 1.5 : math.sin(walk * 0.7) * 0.8;
    _box(c, Rect.fromLTWH(-15, -20 - math.max(0, step) * 4, 12, 21), 3,
        _shade(s.legs));
    _box(c, Rect.fromLTWH(3, -20 - math.max(0, -step) * 4, 12, 21), 3,
        _shade(s.legs));
    _path
      ..reset()
      ..moveTo(-21, -47 - bob)
      ..lineTo(-8, -56 - bob)
      ..lineTo(14, -54 - bob)
      ..lineTo(22, -40 - bob)
      ..lineTo(14, -18 - bob)
      ..lineTo(-14, -18 - bob)
      ..close();
    _shape(c, _c(s.torso));
    _tri(c, -21, -47 - bob, -8, -56 - bob, -6, -34 - bob, _light(s.torso));
    // Glowing core and cracks.
    final pulse = 0.5 + 0.5 * math.sin(walk * 2);
    _dot(c, 2, -34 - bob, 9 + pulse * 2, s.trim.withValues(alpha: 0.35));
    _circle(c, 2, -34 - bob, 5, _c(s.trim));
    _l
      ..strokeWidth = 1.6
      ..color = _c(s.trim);
    c.drawLine(Offset(6, -36 - bob), Offset(16, -42 - bob), _l);
    c.drawLine(Offset(-2, -32 - bob), Offset(-12, -26 - bob), _l);
    // Head and fists.
    _box(c, Rect.fromLTWH(-9, -68 - bob, 19, 15), 4, _c(s.torso));
    for (final sx in const [-1.0, 1.0]) {
      _dot(c, fx * 3 + sx * 4, -61 - bob, 2.4, _c(s.trim));
      _box(c, Rect.fromLTWH(sx * 26 - 8, -30 - bob + step * sx * 4, 16, 17), 5,
          _c(s.skin));
    }
  }

  void _spider(
      Canvas c, HumanoidStyle s, double walk, bool moving, double flip) {
    c.save();
    c.scale(flip, 1);
    for (var i = 0; i < 3; i++) {
      final k = math.sin(walk * 2 + i * 2) * (moving ? 4 : 1);
      for (final sx in const [-1.0, 1.0]) {
        final knee = Offset(sx * (17 + i * 2), -22.0 + i * 5);
        _limb(c, Offset(sx * 6, -15.0 + i), knee, 2.6, _c(s.legs));
        _limb(c, knee, Offset(sx * (22 + i * 3) + k, -1), 2.2, _c(s.legs));
      }
    }
    _oval(c, const Rect.fromLTWH(-17, -29, 30, 24), _c(s.torso));
    _oval(c, const Rect.fromLTWH(-12, -28, 22, 15), _c(s.skin));
    _limb(c, const Offset(-2, -28), const Offset(-2, -8), 1, _c(s.trim));
    _dot(c, -7, -23, 2.4, _light(s.skin));
    _circle(c, 14, -15, 8, _c(s.torso));
    _dot(c, 16, -17, 2.4, _c(s.trim));
    _dot(c, 19, -12, 1.6, _c(s.trim));
    _tri(c, 18, -9, 24, -5, 17, -5, HumanoidPainter._white);
    c.restore();
  }

  void _scorpion(
      Canvas c, HumanoidStyle s, double walk, bool moving, double flip) {
    c.save();
    c.scale(flip, 1);
    for (var i = 0; i < 4; i++) {
      final x = -13.0 + i * 7;
      final k = math.sin(walk * 2 + i * 1.8) * (moving ? 4 : 1);
      _limb(c, Offset(x, -11), Offset(x - 5 + k, -1), 2.6, _c(s.legs));
    }
    // Segmented tail curling over the back.
    final sway = math.sin(walk * 1.2) * 2;
    const tail = [(-18.0, -16.0), (-25.0, -24.0), (-25.0, -34.0), (-17.0, -42.0), (-7.0, -44.0)];
    for (var i = 0; i < tail.length; i++) {
      _circle(c, tail[i].$1 + sway * i / 4, tail[i].$2, 7.0 - i * 0.6,
          _c(i.isEven ? s.torso : s.skin));
    }
    _tri(c, -5 + sway, -48, 6 + sway, -39, -6 + sway, -40, _c(s.trim));
    _oval(c, const Rect.fromLTWH(-20, -23, 38, 17), _c(s.skin));
    _oval(c, const Rect.fromLTWH(-12, -22, 22, 9), _c(s.torso));
    // Head and pincers.
    _circle(c, 17, -15, 8, _c(s.skin));
    _dot(c, 18, -19, 2.2, _c(s.trim));
    _dot(c, 23, -17, 1.6, _c(s.trim));
    final snap = math.sin(walk * 2.4).abs() * 4;
    for (final (y, d) in const [(-24.0, -1.0), (-6.0, 1.0)]) {
      _limb(c, const Offset(17, -13), Offset(27, y), 3.4, _c(s.legs));
      _tri(c, 24, y - 5, 40, y - 3 * d - snap, 30, y, _c(s.skin));
      _tri(c, 24, y + 5, 40, y + 3 * d + snap, 30, y, _c(s.torso));
    }
    c.restore();
  }

  void _mushroom(
      Canvas c, HumanoidStyle s, double walk, bool moving, double fx) {
    final hop = moving ? math.sin(walk).abs() * 4 : math.sin(walk) * 0.8;
    _oval(c, Rect.fromLTWH(-13, -6 - hop * 0.3, 11, 7), _shade(s.legs));
    _oval(c, Rect.fromLTWH(2, -6 - hop * 0.3, 11, 7), _shade(s.legs));
    _box(c, Rect.fromLTWH(-12, -30 - hop, 24, 27), 10, _c(s.skin));
    _eyes(c, fx * 3, -19 - hop, const Color(0xFF7A1F1F));
    _path
      ..reset()
      ..moveTo(-25, -28 - hop)
      ..cubicTo(-24, -62 - hop, 24, -62 - hop, 25, -28 - hop)
      ..quadraticBezierTo(0, -37 - hop, -25, -28 - hop)
      ..close();
    _shape(c, _c(s.torso));
    _dot(c, -11, -44 - hop, 5, _c(s.trim));
    _dot(c, 7, -48 - hop, 3.6, _c(s.trim));
    _dot(c, 15, -37 - hop, 3, _c(s.trim));
    for (var i = 0; i < 3; i++) {
      final f = (walk * 0.12 + i * 0.33) % 1;
      _dot(c, math.sin(i * 2.6 + walk) * 22, -40 - f * 24, 2.2,
          Color.fromRGBO(200, 255, 140, 1 - f));
    }
  }

  void _ghost(Canvas c, HumanoidStyle s, double walk, double fx) {
    final y = -8 + math.sin(walk * 1.1) * 4;
    final w = math.sin(walk * 2.2) * 3;
    _p.color = _c(s.torso).withValues(alpha: 0.22);
    c.drawCircle(Offset(0, y - 30), 26, _p);
    _path
      ..reset()
      ..moveTo(-15, y - 6)
      ..cubicTo(-22, y - 62, 22, y - 62, 15, y - 6)
      ..quadraticBezierTo(10, y - 14 + w, 6, y - 2)
      ..quadraticBezierTo(1, y - 12 - w, -4, y + 2)
      ..quadraticBezierTo(-9, y - 12 + w, -15, y - 6)
      ..close();
    _shape(c, _c(s.skin).withValues(alpha: 0.85));
    for (final sx in const [-1.0, 1.0]) {
      _limb(c, Offset(sx * 13, y - 24), Offset(sx * 22, y - 18 + w), 3,
          _c(s.torso).withValues(alpha: 0.85));
      _oval(
          c,
          Rect.fromCenter(
              center: Offset(fx * 3 + sx * 5, y - 32), width: 6, height: 9),
          HumanoidPainter._ink);
      _dot(c, fx * 3 + sx * 5, y - 31, 1.7, _c(s.trim));
    }
    _oval(c, Rect.fromCenter(center: Offset(fx * 3, y - 22), width: 6, height: 7),
        HumanoidPainter._ink);
  }
}
