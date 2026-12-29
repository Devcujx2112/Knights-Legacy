import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';
import '../enemies/enemy.dart';

/// Golden Dragon Saber skill: a serpentine dragon bursts from the blade and
/// weaves through the enemy ranks.
class DragonSpirit extends PositionComponent with HasGameReference<KnightGame> {
  DragonSpirit({required Vector2 at, required double angle, required this.color})
      : _cx = math.cos(angle),
        _sy = math.sin(angle),
        _angle = angle,
        super(position: at + Vector2(0, -28), priority: 100000);

  static const double speed = 520;
  static const double life = 1.8;
  static const int segs = 20;
  static const double gap = 16;
  final Color color;
  final double _cx, _sy, _angle;
  double _t = 0;
  final Set<Enemy> _hit = {};
  final Path _path = Path();
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  Offset _at(double s) {
    final wob = math.sin(s * 0.013) * 66 * math.min(1, s / 140);
    return Offset(_cx * s - _sy * wob, _sy * s + _cx * wob);
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    final head = speed * _t;
    final list = game.pool.active;
    for (var k = 0; k < segs; k += 3) {
      final s = head - k * gap;
      if (s < 0) break;
      final o = _at(s);
      final wx = x + o.dx, wy = y + o.dy;
      for (var i = list.length - 1; i >= 0; i--) {
        final e = list[i];
        if (!e.alive || _hit.contains(e)) continue;
        final dx = e.x - wx, dy = e.y - 28 - wy;
        final r = 46 + e.radius;
        if (dx * dx + dy * dy > r * r) continue;
        _hit.add(e);
        game.skills.strike(e, 4.5, _angle);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final head = speed * _t;
    final fade = ((life - _t) / 0.35).clamp(0.0, 1.0);
    const belly = Color(0xFFFFF3B8);
    const dark = Color(0xFFB8741A);
    // Body, tail first so the head overlaps.
    for (var i = segs - 1; i >= 1; i--) {
      final s = head - i * gap;
      if (s < 0) continue;
      final o = _at(s);
      final r = 15.0 * (1 - i / segs) + 4;
      _f.color = color.withValues(alpha: 0.22 * fade);
      canvas.drawCircle(o, r + 9, _f);
      _f.color = (i.isEven ? color : dark).withValues(alpha: fade);
      canvas.drawCircle(o, r, _f);
      _f.color = belly.withValues(alpha: 0.85 * fade);
      canvas.drawCircle(o.translate(0, r * 0.35), r * 0.5, _f);
      if (i % 3 == 0) {
        // Dorsal fins.
        final p = _at(s + 8);
        final dir = math.atan2(p.dy - o.dy, p.dx - o.dx);
        final nx = math.sin(dir), ny = -math.cos(dir);
        _path
          ..reset()
          ..moveTo(o.dx - math.cos(dir) * 6, o.dy - math.sin(dir) * 6)
          ..lineTo(o.dx + nx * (r + 9) - math.cos(dir) * 8,
              o.dy + ny * (r + 9) - math.sin(dir) * 8)
          ..lineTo(o.dx + math.cos(dir) * 6, o.dy + math.sin(dir) * 6)
          ..close();
        _f.color = const Color(0xFFFF8A2E).withValues(alpha: fade);
        canvas.drawPath(_path, _f);
      }
    }
    // Head.
    final h = _at(head), b = _at(head - 8);
    final ang = math.atan2(h.dy - b.dy, h.dx - b.dx);
    canvas.save();
    canvas.translate(h.dx, h.dy);
    canvas.rotate(ang);
    if (math.cos(ang) < 0) canvas.scale(1, -1);
    _f.color = color.withValues(alpha: 0.25 * fade);
    canvas.drawCircle(const Offset(8, 0), 34, _f);
    // Flaming mane.
    for (var i = 0; i < 5; i++) {
      final yy = (i - 2) * 6.5;
      final len = 20 + math.sin(_t * 18 + i) * 6;
      _path
        ..reset()
        ..moveTo(-6, yy - 4)
        ..lineTo(-10 - len, yy + math.sin(_t * 12 + i) * 4)
        ..lineTo(-6, yy + 4)
        ..close();
      _f.color = (i.isEven ? const Color(0xFFFF6A1F) : const Color(0xFFFFB02E))
          .withValues(alpha: fade);
      canvas.drawPath(_path, _f);
    }
    // Horns.
    _l
      ..strokeWidth = 4
      ..color = belly.withValues(alpha: fade);
    for (final sy in const [-1.0, 1.0]) {
      _path
        ..reset()
        ..moveTo(0, sy * 9)
        ..quadraticBezierTo(-14, sy * 20, -28, sy * 17);
      canvas.drawPath(_path, _l);
    }
    // Skull + snout.
    _f.color = color.withValues(alpha: fade);
    canvas.drawOval(const Rect.fromLTRB(-12, -15, 22, 15), _f);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTRB(12, -9, 40, 4),
            const Radius.circular(6)),
        _f);
    _f.color = dark.withValues(alpha: fade);
    final jaw = 6 + math.sin(_t * 16).abs() * 7;
    _path
      ..reset()
      ..moveTo(12, 3)
      ..lineTo(38, 3 + jaw)
      ..lineTo(14, 11)
      ..close();
    canvas.drawPath(_path, _f);
    // Fangs, eye, nostril glow.
    _f.color = const Color(0xFFFFFFFF).withValues(alpha: fade);
    for (var i = 0; i < 3; i++) {
      _path
        ..reset()
        ..moveTo(22.0 + i * 6, 4)
        ..lineTo(24.0 + i * 6, 9)
        ..lineTo(26.0 + i * 6, 4)
        ..close();
      canvas.drawPath(_path, _f);
    }
    canvas.drawCircle(const Offset(10, -5), 4.2, _f);
    _f.color = const Color(0xFFE5202A).withValues(alpha: fade);
    canvas.drawCircle(const Offset(11, -5), 2.2, _f);
    // Whiskers trailing back.
    _l
      ..strokeWidth = 2
      ..color = belly.withValues(alpha: fade);
    for (final sy in const [-1.0, 1.0]) {
      _path
        ..reset()
        ..moveTo(36, sy * 3 - 3)
        ..quadraticBezierTo(24, sy * 22 + math.sin(_t * 9) * 5, 2,
            sy * 26 + math.sin(_t * 9 + 1) * 7);
      canvas.drawPath(_path, _l);
    }
    // Breath sparks.
    for (var i = 0; i < 6; i++) {
      final f = (_t * 4 + i * 0.17) % 1;
      _f.color = const Color(0xFFFFE08A).withValues(alpha: (1 - f) * fade);
      canvas.drawCircle(
          Offset(42 + f * 46, math.sin(i * 2.7) * 12 * f + 2), 3 * (1 - f) + 1,
          _f);
    }
    canvas.restore();
  }
}
