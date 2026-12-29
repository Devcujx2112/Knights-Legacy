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

  void _spawn(LootKind k, Vector2 at,
      {int amount = 1, WeaponDef weapon = Weapons.ironSword}) {
    final d = _free.isNotEmpty ? _free.removeLast() : LootDrop();
    d.spawn(k, at, _rng, amount: amount, weapon: weapon);
    game.world.add(d);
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
        if (d.weapon.rarity.index > p.weapon.rarity.index) {
          p.equip(d.weapon);
          game.shake(5);
          game.world.add(DamageText.label(
              at: at,
              text: d.weapon.name,
              color: d.weapon.rarity.color,
              fontSize: 20,
              life: 1.4,
              rise: 30));
        } else {
          // Duplicate / weaker sword is salvaged for gold.
          final g = 5 * (d.weapon.rarity.index + 1);
          game.gold.value += g;
          game.world.add(
              DamageText.label(at: at, text: '+$g gold', color: _gold));
        }
    }
    d.active = false;
    d.removeFromParent();
    _free.add(d);
  }
}
