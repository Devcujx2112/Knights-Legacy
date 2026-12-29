import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/weapon_config.dart';
import '../../knight_game.dart';
import '../../rendering/weapon_painter.dart';
import '../../world/arena_world.dart';

enum LootKind { coin, weapon, potion }

/// Pooled ground item: pops out of the dead enemy, bounces, glows, and is
/// pulled to the knight once inside the magnet radius.
class LootDrop extends PositionComponent with HasGameReference<KnightGame> {
  LootDrop() : super(anchor: Anchor.center);

  static const double magnetRadius = 120;
  static const double pickupRadius = 20;

  LootKind kind = LootKind.coin;
  int amount = 1;
  WeaponDef weapon = Weapons.ironSword;
  bool active = false;

  final Vector2 _vel = Vector2.zero();
  double _h = 0, _vh = 0, _t = 0, _pull = 0;

  final Paint _p = Paint();
  final Paint _l = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final WeaponPainter _weaponPainter = WeaponPainter();

  void spawn(LootKind k, Vector2 at, math.Random rng,
      {int amount = 1, WeaponDef weapon = Weapons.ironSword}) {
    kind = k;
    this.amount = amount;
    this.weapon = weapon;
    position.setFrom(at);
    final a = rng.nextDouble() * math.pi * 2;
    final s = 60 + rng.nextDouble() * 110;
    _vel.setValues(math.cos(a) * s, math.sin(a) * s);
    _h = 12;
    _vh = 210 + rng.nextDouble() * 90;
    _t = rng.nextDouble() * 0.2;
    _pull = 0;
    active = true;
  }

  @override
  void update(double dt) {
    if (!active) return;
    _t += dt;
    // Pop-out arc with a couple of bounces.
    if (_h > 0 || _vh > 0) {
      _vh -= 900 * dt;
      _h += _vh * dt;
      position.addScaled(_vel, dt);
      if (_h <= 0) {
        _h = 0;
        if (_vh < -90) {
          _vh = -_vh * 0.42;
          _vel.scale(0.5);
        } else {
          _vh = 0;
          _vel.setZero();
        }
      }
      final b = ArenaWorld.bounds.deflate(20);
      position.x = position.x.clamp(b.left, b.right);
      position.y = position.y.clamp(b.top, b.bottom);
    }
    final p = game.player;
    if (_t > 0.45 && !p.isDead) {
      final dx = p.x - x, dy = p.y - 18 - y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d < pickupRadius) {
        game.loot.collect(this);
        return;
      }
      if (d < magnetRadius || _pull > 0) {
        _pull = math.min(_pull + 900 * dt, 520);
        x += dx / d * _pull * dt;
        y += dy / d * _pull * dt;
      }
    }
    priority = position.y.toInt() - 4;
  }

  @override
  void render(Canvas canvas) {
    _p.color = const Color(0x55000000);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 5), _p);
    final float = _h > 0 ? _h : 3 + math.sin(_t * 4) * 2;
    canvas.translate(0, -float - 6);
    switch (kind) {
      case LootKind.coin:
        _coin(canvas);
      case LootKind.weapon:
        _sword(canvas);
      case LootKind.potion:
        _potion(canvas);
    }
  }

  void _coin(Canvas c) {
    final spin = math.cos(_t * 7).abs() * 0.75 + 0.25;
    final big = amount >= 5;
    final r = big ? 8.5 : 6.5;
    _p.color = const Color(0x33FFD54A);
    c.drawCircle(Offset.zero, r + 5, _p);
    _p.color = const Color(0xFFB8860B);
    c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2 * spin + 2, height: r * 2 + 2),
        _p);
    _p.color = const Color(0xFFFFD54A);
    c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2 * spin, height: r * 2), _p);
    _p.color = const Color(0xFFFFF3B0);
    c.drawOval(
        Rect.fromCenter(
            center: Offset(-r * 0.25 * spin, -r * 0.3),
            width: r * 0.7 * spin,
            height: r * 0.9),
        _p);
  }

  void _sword(Canvas c) {
    final col = weapon.fxColor;
    final pulse = 0.5 + 0.5 * math.sin(_t * 5);
    // Rarity beam + halo so rare drops read from far away.
    final tier = weapon.rarity.index;
    _p.color = col.withValues(alpha: 0.10 + 0.06 * pulse);
    c.drawRect(
        Rect.fromLTWH(
            -3.0 - tier, -70.0 - tier * 14, 6.0 + tier * 2, 70.0 + tier * 14),
        _p);
    _p.color = col.withValues(alpha: 0.16 + 0.10 * pulse);
    c.drawCircle(Offset.zero, 17.0 + tier * 2 + pulse * 3, _p);
    _l
      ..strokeWidth = 1.5
      ..color = col.withValues(alpha: 0.8);
    c.drawCircle(Offset.zero, 17.0 + tier * 2, _l);

    c.save();
    c.rotate(-math.pi / 4 + math.sin(_t * 2) * 0.15);
    c.scale(0.72);
    c.translate(-weapon.type.length / 2, 0);
    _weaponPainter.paint(c, weapon, _t);
    c.restore();
  }

  void _potion(Canvas c) {
    _p.color = const Color(0x33FF5A6E);
    c.drawCircle(Offset.zero, 12, _p);
    _p.color = const Color(0xFFE8F0F5);
    c.drawRect(const Rect.fromLTWH(-2.5, -10, 5, 5), _p);
    _p.color = const Color(0xFF8A5A2B);
    c.drawRect(const Rect.fromLTWH(-3, -12, 6, 3), _p);
    _p.color = const Color(0xFFE5334B);
    c.drawCircle(const Offset(0, 0), 7, _p);
    _p.color = const Color(0xFFFF9AA8);
    c.drawCircle(const Offset(-2.5, -2.5), 2, _p);
  }
}
