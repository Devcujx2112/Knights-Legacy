import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';

enum HazardLook { rock, meteor, ice, light, sand }

/// Base for telegraphed boss attacks: a warning, then the hit.
abstract class _Hazard extends PositionComponent
    with HasGameReference<KnightGame> {
  _Hazard(this.warn, this.damage, this.color, Vector2 at)
      : super(position: at.clone(), priority: -1);

  static const double after = 0.4;
  final double warn;
  final double damage;
  final Color color;
  double t = 0;
  bool _hit = false;
  final Paint p = Paint();
  final Path path = Path();

  /// Whether the knight (feet at [dx],[dy] from the origin) is inside.
  bool covers(double dx, double dy, double r);

  double get charge => (t / warn).clamp(0.0, 1.0);
  double get fade => (1 - (t - warn) / after).clamp(0.0, 1.0);

  @override
  void update(double dt) {
    t += dt;
    final player = game.player;
    if (!_hit && t >= warn) {
      _hit = true;
      game.shake(8);
      if (!player.isDead &&
          covers(player.x - x, player.y - y, player.radius * 0.6)) {
        player.takeDamage(damage);
      }
    }
    if (t >= warn + after) removeFromParent();
  }
}

class HazardCircle extends _Hazard {
  HazardCircle(
      {required Vector2 at,
      required this.radius,
      required double warn,
      required double damage,
      required Color color,
      this.look = HazardLook.rock})
      : super(warn, damage, color, at);

  final double radius;
  final HazardLook look;

  @override
  bool covers(double dx, double dy, double r) {
    final d = radius + r;
    return dx * dx + dy * dy <= d * d;
  }

  @override
  void render(Canvas canvas) {
    if (t < warn) {
      p
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: 0.18);
      canvas.drawCircle(Offset.zero, radius, p);
      p.color = color.withValues(alpha: 0.35);
      canvas.drawCircle(Offset.zero, radius * charge, p);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = color;
      canvas.drawCircle(Offset.zero, radius, p);
      p.style = PaintingStyle.fill;
      // The thing falling from the sky.
      if (look == HazardLook.meteor && charge > 0.4) {
        final f = (1 - charge) / 0.6;
        final o = Offset(120 * f, -320 * f);
        p.color = const Color(0x99FF7A2E);
        canvas.drawCircle(o + const Offset(14, -36), 9, p);
        canvas.drawCircle(o + const Offset(7, -18), 13, p);
        p.color = const Color(0xFF3A1A10);
        canvas.drawCircle(o, 17, p);
        p.color = const Color(0xFFFFB02E);
        canvas.drawCircle(o + const Offset(-5, 4), 7, p);
      }
      return;
    }
    final a = fade;
    p
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.55 * a);
    canvas.drawCircle(Offset.zero, radius * (1 + (1 - a) * 0.2), p);
    switch (look) {
      case HazardLook.ice || HazardLook.rock || HazardLook.sand:
        for (var i = 0; i < 7; i++) {
          final ang = i * 0.9;
          final r = i == 0 ? 0.0 : radius * 0.65;
          final bx = math.cos(ang) * r, by = math.sin(ang) * r * 0.7;
          final h = radius * (i == 0 ? 1.4 : 0.8) * math.min(1, (t - warn) * 9);
          path
            ..reset()
            ..moveTo(bx - 11, by)
            ..lineTo(bx + 2, by - h)
            ..lineTo(bx + 12, by)
            ..close();
          p.color = (look == HazardLook.ice
                  ? const Color(0xFFD8F6FF)
                  : look == HazardLook.sand
                      ? const Color(0xFFE8C070)
                      : const Color(0xFF9C8A76))
              .withValues(alpha: a);
          canvas.drawPath(path, p);
        }
      case HazardLook.light:
        for (final (w, c) in [
          (radius * 1.4, color.withValues(alpha: 0.35 * a)),
          (radius * 0.7, Color.fromRGBO(255, 255, 240, a)),
        ]) {
          p.color = c;
          canvas.drawRect(Rect.fromLTWH(-w / 2, -520, w, 520), p);
        }
      case HazardLook.meteor:
        p.color = Color.fromRGBO(255, 230, 150, a);
        canvas.drawCircle(const Offset(0, -10), radius * 0.6 * a, p);
    }
  }
}

/// A straight strip along [angle2] starting at the origin.
class HazardLine extends _Hazard {
  HazardLine(
      {required Vector2 at,
      required this.angle2,
      required this.length,
      required this.width2,
      required double warn,
      required double damage,
      required Color color,
      this.spikes = true})
      : super(warn, damage, color, at);

  final double angle2;
  final double length;
  final double width2;
  final bool spikes;

  @override
  bool covers(double dx, double dy, double r) {
    final c = math.cos(angle2), s = math.sin(angle2);
    final along = dx * c + dy * s, side = (-dx * s + dy * c).abs();
    return along >= 0 && along <= length && side <= width2 / 2 + r;
  }

  @override
  void render(Canvas canvas) {
    canvas.rotate(angle2);
    final half = width2 / 2;
    if (t < warn) {
      p.color = color.withValues(alpha: 0.18);
      canvas.drawRect(Rect.fromLTWH(0, -half, length, width2), p);
      p.color = color.withValues(alpha: 0.4);
      canvas.drawRect(Rect.fromLTWH(0, -half, length * charge, width2), p);
      return;
    }
    if (!spikes) return;
    final a = fade;
    p.color = color.withValues(alpha: 0.5 * a);
    canvas.drawRect(Rect.fromLTWH(0, -half, length, width2), p);
    for (var x = 20.0; x < length; x += 30) {
      path
        ..reset()
        ..moveTo(x - 13, 6)
        ..lineTo(x + 4, -half - 14)
        ..lineTo(x + 13, 6)
        ..close();
      p.color = Color.fromRGBO(255, 255, 255, 0.9 * a);
      canvas.drawPath(path, p);
    }
  }
}

/// Four rotating beams around the boss.
class HazardBeams extends PositionComponent
    with HasGameReference<KnightGame> {
  HazardBeams(
      {required Vector2 at,
      required this.damage,
      required this.color,
      required this.start,
      required this.spin})
      : super(position: at.clone(), priority: 90000);

  static const double warn = 0.9, life = 3.4, length = 330;
  final double damage;
  final Color color;
  final double start;
  final double spin;
  double _t = 0, _cool = 0;
  final Paint _p = Paint();

  double get _angle => start + math.max(0, _t - warn) * spin;

  @override
  void update(double dt) {
    _t += dt;
    _cool -= dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    final player = game.player;
    if (_t < warn || _cool > 0 || player.isDead) return;
    final dx = player.x - x, dy = player.y - y;
    final d = math.sqrt(dx * dx + dy * dy);
    if (d > length || d < 1) return;
    final a = math.atan2(dy, dx) - _angle;
    // Distance to the nearest of the four arms.
    final off = (a % (math.pi / 2));
    final nearest = math.min(off, math.pi / 2 - off);
    if (math.sin(nearest) * d < 20) {
      _cool = 0.6;
      player.takeDamage(damage);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.rotate(_angle);
    final live = _t >= warn;
    final a = math.min(1.0, (life - _t) / 0.3);
    for (var i = 0; i < 4; i++) {
      if (live) {
        _p.color = color.withValues(alpha: 0.45 * a);
        canvas.drawRect(const Rect.fromLTWH(0, -18, length, 36), _p);
        _p.color = Color.fromRGBO(255, 255, 245, a);
        canvas.drawRect(const Rect.fromLTWH(0, -6, length, 12), _p);
      } else {
        _p.color = color.withValues(alpha: 0.3);
        canvas.drawRect(const Rect.fromLTWH(0, -3, length, 6), _p);
      }
      canvas.rotate(math.pi / 2);
    }
  }
}
