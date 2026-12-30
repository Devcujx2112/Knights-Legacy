import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../data/configs/weapon_config.dart';
import '../components/effects/bolt_effect.dart';
import '../components/effects/hit_burst.dart';
import '../components/effects/slash_effect.dart';
import '../components/enemies/enemy.dart';
import '../components/skills/player_arrow.dart';
import '../knight_game.dart';

/// Auto-targeting sword combat: finds the nearest enemy in range, turns the
/// knight toward it, swings, and damages every enemy inside the swing arc.
class CombatSystem extends Component with HasGameReference<KnightGame> {
  double _cooldown = 0;
  final math.Random _rng = math.Random();

  @override
  void update(double dt) {
    final p = game.player;
    if (p.isDead) return;
    _cooldown -= dt;
    if (_cooldown > 0) return;

    Enemy? nearest;
    var best = double.infinity;
    for (final e in game.pool.active) {
      if (!e.alive) continue;
      final d = e.position.distanceTo(p.position) - e.radius;
      if (d < best) {
        best = d;
        nearest = e;
      }
    }
    if (nearest == null || best > p.attackRange) return;

    _cooldown = p.attackCooldown;
    final w = p.weapon;
    final aim = math.atan2(nearest.y - p.y, nearest.x - p.x);
    p.swingToward(aim);
    final crit = _rng.nextDouble() < p.critChance;
    final dmg = p.damage * (crit ? p.critMultiplier : 1);
    if (w.type.ranged) {
      // The arrow applies damage and on-hit effects when it lands.
      game.world.add(PlayerArrow(
          at: p.position + Vector2(math.cos(aim) * 14, -28),
          angle: math.atan2(
              nearest.y - 24 - (p.y - 28), nearest.x - p.x),
          damage: dmg,
          crit: crit,
          pierce: w.type.pierce,
          color: w.fxColor,
          heavy: w.type == WeaponType.crossbow,
          rage: true));
      return;
    }
    final arcHalf = w.type.arcHalf;
    game.world.add(SlashEffect(
      at: p.position + Vector2(math.cos(aim) * 14, math.sin(aim) * 14 - 30),
      angle0: aim,
      radius: p.attackRange * 0.72,
      sweep: math.min(arcHalf * 2, math.pi * 2),
      crit: crit,
      color: w.fxColor,
      tier: w.rarity.index,
    ));
    var hits = 0;
    // Copy: killing an enemy mutates pool.active.
    final targets = List<Enemy>.of(game.pool.active);
    for (final e in targets) {
      if (!e.alive) continue;
      final dx = e.x - p.x, dy = e.y - p.y;
      final d = math.sqrt(dx * dx + dy * dy) - e.radius;
      if (d > p.attackRange) continue;
      final ang = math.atan2(dy, dx);
      var diff = (ang - aim).abs() % (2 * math.pi);
      if (diff > math.pi) diff = 2 * math.pi - diff;
      if (diff > arcHalf) continue;
      hits++;
      game.world.add(HitBurst(
          at: e.position + Vector2(0, -e.config.style.height * 0.5),
          color: w.fxColor,
          big: crit));
      e.takeDamage(dmg, crit: crit, fromAngle: ang);
      if (!e.alive) continue;
      switch (w.element) {
        case WeaponElement.fire:
          e.ignite(dmg * 0.35, 2.0);
          game.spreadFire(e, dmg * 0.18, 2.0);
        case WeaponElement.ice:
          e.chill(1.8);
        case WeaponElement.holy || WeaponElement.iron:
          break;
      }
    }
    game.skills.addRage(hits);
    if (hits > 0 && w.element == WeaponElement.holy) p.heal(2.0 * hits);
    if (hits > 0 && w.lightning) {
      _chain(nearest, targets, dmg * 0.5);
    }
    if (crit || w.type == WeaponType.hammer) game.shake(crit ? 7 : 4);
  }

  /// Lightning jumps from the main target to up to 3 nearby enemies.
  void _chain(Enemy from, List<Enemy> targets, double dmg) {
    var src = from;
    var jumps = 0;
    for (final e in targets) {
      if (jumps >= 3) break;
      if (!e.alive || identical(e, from)) continue;
      if (e.position.distanceTo(src.position) > 170) continue;
      game.world.add(BoltEffect(
          from: src.position + Vector2(0, -30),
          to: e.position + Vector2(0, -30)));
      e.takeDamage(dmg, color: const Color(0xFFFFF27A));
      src = e;
      jumps++;
    }
  }
}
