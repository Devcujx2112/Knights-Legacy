import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/weapon_config.dart';
import '../../knight_game.dart';
import '../../rendering/weapon_painter.dart';
import 'skill_fx.dart';

/// Hammer of Judgment skill: a colossal hammer of light drops from heaven,
/// obliterating a huge area and healing the knight.
class JudgmentHammer extends PositionComponent
    with HasGameReference<KnightGame> {
  JudgmentHammer({required Vector2 at, required this.weapon})
      : super(position: at.clone(), priority: 100000);

  static const double charge = 0.6;
  static const double life = 1.9;
  static const double radius = 300;
  final WeaponDef weapon;
  double _t = 0;
  bool _done = false;
  final WeaponPainter _painter = WeaponPainter();
  final Paint _f = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) {
      removeFromParent();
      return;
    }
    if (_done || _t < charge) return;
    _done = true;
    game.skills.hitArea(x, y, radius, 7, stun: 3, fx: false);
    game.player.heal(game.player.maxHp * 0.3);
    game.flash(const Color(0xFFFFFFFF), 0.75);
    game.hitStop(0.16);
    game.shake(30);
  }

  @override
  void render(Canvas canvas) {
    final fade = _t < life - 0.5 ? 1.0 : ((life - _t) / 0.5).clamp(0.0, 1.0);
    const gold = Color(0xFFFFE9A0);
    SkillFx.magicCircle(canvas, Offset.zero, radius,
        _t * 2, gold, fade * math.min(1, _t / 0.25));
    // Column of light the hammer rides down.
    final col = math.min(1.0, _t / charge);
    for (var i = 0; i < 3; i++) {
      final w = (150.0 - i * 40) * (0.4 + 0.6 * col);
      _f.color = Color.fromRGBO(255, 246, 200, (0.10 + i * 0.09) * fade);
      canvas.drawRect(Rect.fromLTWH(-w / 2, -1200, w, 1200), _f);
    }
    if (_t >= charge) {
      final p = ((_t - charge) / (life - charge)).clamp(0.0, 1.0);
      final a = 1 - p;
      // Shockwave rings + radial rays.
      canvas.save();
      canvas.scale(1, 0.6);
      for (var k = 0; k < 3; k++) {
        final rp = (p * 1.6 - k * 0.18).clamp(0.0, 1.0);
        if (rp <= 0) continue;
        _l
          ..strokeWidth = 26 * (1 - rp) + 3
          ..color = gold.withValues(alpha: (1 - rp) * 0.9);
        canvas.drawCircle(Offset.zero, radius * 1.15 * rp, _l);
      }
      _f.color = Color.fromRGBO(255, 250, 220, 0.5 * a);
      canvas.drawCircle(Offset.zero, radius * math.min(1, p * 3), _f);
      canvas.restore();
      _l
        ..strokeWidth = 5
        ..color = const Color(0xFFFFFFFF).withValues(alpha: a);
      for (var i = 0; i < 16; i++) {
        final ang = i * math.pi / 8 + 0.2;
        final r0 = 50 + 240 * p, r1 = r0 + 70 * a;
        canvas.drawLine(
            Offset(math.cos(ang) * r0, math.sin(ang) * r0 * 0.6 - 20),
            Offset(math.cos(ang) * r1, math.sin(ang) * r1 * 0.6 - 20),
            _l);
      }
    }
    // The hammer itself: falls head-first, then stands and fades.
    final drop = _t < charge ? 1 - Curves.easeIn(_t / charge) : 0.0;
    canvas.save();
    canvas.translate(0, -900 * drop);
    canvas.rotate(math.pi / 2);
    canvas.scale(6.5);
    canvas.translate(-weapon.type.length - 1, 0);
    canvas.saveLayer(
        null, Paint()..color = Color.fromRGBO(255, 255, 255, fade));
    _painter.paint(canvas, weapon, _t);
    canvas.restore();
    canvas.restore();
  }
}

class Curves {
  static double easeIn(double t) => t * t * t;
}
