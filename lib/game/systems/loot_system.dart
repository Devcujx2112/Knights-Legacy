import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../../data/configs/enemy_config.dart';
import '../../data/configs/weapon_config.dart';
import '../components/effects/damage_text.dart';
import '../components/enemies/enemy.dart';
import '../components/loot/loot_drop.dart';
import '../knight_game.dart';

/// Rolls each enemy's drop table on death, pools ground items and applies
/// pickups (gold, weapon upgrade, healing).
class LootSystem extends Component with HasGameReference<KnightGame> {
  final math.Random _rng = math.Random();
  final List<LootDrop> _free = [];
  static const _gold = Color(0xFFFFD54A);

  void dropFrom(Enemy e) {
    final t = e.config.drops;
    if (_rng.nextDouble() < t.coinChance) {
      var total = t.coinMin + _rng.nextInt(t.coinMax - t.coinMin + 1);
      // Split into a few coins; big piles become 5-value coins.
      while (total > 0) {
        final v = total >= 5 ? 5 : 1;
        _spawn(LootKind.coin, e.position, amount: v);
        total -= v;
      }
    }
    if (_rng.nextDouble() < t.weaponChance * DropTuning.weaponMult) {
      _spawn(LootKind.weapon, e.position, weapon: Weapons.rollDrop(_rng));
    }
    if (_rng.nextDouble() < t.potionChance * DropTuning.potionMult) {
      _spawn(LootKind.potion, e.position);
    }
  }

  /// How close the knight must stand, and for how long, to swap.
  static const double swapRange = 42;
  static const double swapTime = 0.8;
  final List<LootDrop> _weapons = [];
  LootDrop? _holding;
  double _held = 0;

  void _spawn(LootKind k, Vector2 at,
      {int amount = 1,
      WeaponDef weapon = Weapons.ironSword,
      int stars = 1,
      bool starUsed = false}) {
    final d = _free.isNotEmpty ? _free.removeLast() : LootDrop();
    d.spawn(k, at, _rng,
        amount: amount, weapon: weapon, stars: stars, starUsed: starUsed);
    if (k == LootKind.weapon) _weapons.add(d);
    game.world.add(d);
  }

  /// Standing still on a weapon fills its ring, then swaps to it.
  ///
  /// Only a weapon the knight has walked up to counts: one that lands at
  /// their feet mid-fight (or the one just put down) is ignored until they
  /// step off it, so nothing is swapped by accident.
  @override
  void update(double dt) {
    final p = game.player;
    LootDrop? best;
    var bestD = swapRange * swapRange;
    for (final d in _weapons) {
      if (!d.swappable) continue;
      final dist = d.position.distanceToSquared(p.position);
      if (dist >= swapRange * swapRange) {
        d.armed = true;
      } else if (d.armed && dist < bestD) {
        bestD = dist;
        best = d;
      }
    }
    final still = !p.isDead && p.velocity.length2 < 144;
    if (best != _holding || !still) {
      _holding?.hold = 0;
      _holding = best;
      _held = 0;
    }
    if (best == null || !still) return;
    _held += dt;
    best.hold = math.min(_held / swapTime, 1);
    if (_held >= swapTime) _swap(best);
  }

  /// Takes [d]; the current weapon is left on the ground.
  void _swap(LootDrop d) {
    final p = game.player;
    final oldWeapon = p.weapon;
    final oldStars = p.stars;
    final next = d.weapon;
    // Same element keeps your stars; another element brings its own.
    final level = next.element == oldWeapon.element ? oldStars : d.stars;
    _holding = null;
    p.equip(next, level: level);
    game.shake(5);
    _announce(next.name, next.rarity.color);
    _spawn(LootKind.weapon, p.position,
        weapon: oldWeapon, stars: oldStars, starUsed: true);
    // Discard after spawning so the pool cannot hand back the same object.
    discard(d);
  }

  void discard(LootDrop d) {
    if (_holding == d) _holding = null;
    d.active = false;
    d.removeFromParent();
    _weapons.remove(d);
    _free.add(d);
  }

  void _announce(String text, Color color) {
    game.world.add(DamageText.label(
        at: game.player.position + Vector2(0, -74),
        text: text,
        color: color,
        fontSize: 20,
        life: 1.4,
        rise: 30));
  }

  void collect(LootDrop d) {
    final p = game.player;
    final at = p.position + Vector2(0, -74);
    switch (d.kind) {
      case LootKind.coin:
        game.gold.value += d.amount;
      case LootKind.potion:
        p.heal(25);
        game.world.add(DamageText.label(
            at: at, text: '+25 HP', color: const Color(0xFF6BE58A)));
      case LootKind.weapon:
        if (p.stars < Stars.max) {
          p.equip(p.weapon, level: p.stars + 1);
          game.shake(5);
          _announce('${p.weapon.element.label} ${Stars.text(p.stars)}',
              p.weapon.element.color);
          // A different weapon of this element stays, ready to swap to.
          if (d.weapon.id != p.weapon.id) {
            d.starUsed = true;
            return;
          }
        } else {
          // Already at max level: salvage the copy.
          final g = 5 * (d.weapon.rarity.index + 1);
          game.gold.value += g;
          game.world.add(
              DamageText.label(at: at, text: '+$g gold', color: _gold));
        }
    }
    discard(d);
  }
}
