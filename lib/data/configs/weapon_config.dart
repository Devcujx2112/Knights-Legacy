import 'dart:math' as math;
import 'dart:ui';

/// Rarity tiers. [weight] is the relative chance when a weapon drop is rolled.
enum WeaponRarity {
  common('Common', Color(0xFFB9C2CC), 1.0, 0),
  silver('Silver', Color(0xFFE8EEF5), 1.25, 55),
  gold('Gold', Color(0xFFFFC94D), 1.6, 27),
  diamond('Diamond', Color(0xFF5FE3FF), 2.1, 12),
  legendary('Legendary', Color(0xFFFF7A2E), 2.8, 5),
  divine('Divine', Color(0xFFFFF6C2), 3.8, 1);

  const WeaponRarity(this.label, this.color, this.damageMult, this.weight);
  final String label;
  final Color color;
  final double damageMult;
  final int weight;

  /// Weighted roll over droppable tiers; [roll] is 0..1.
  static WeaponRarity roll(double roll) {
    final total = values.fold<int>(0, (s, r) => s + r.weight);
    var x = roll * total;
    for (final r in values) {
      if (r.weight == 0) continue;
      x -= r.weight;
      if (x < 0) return r;
    }
    return silver;
  }
}

/// Weapon families: each has its own silhouette, reach, speed and swing arc.
enum WeaponType {
  sword('Sword', 32, 1.0, 1.0, 1.0, 0.45),
  saber('Saber', 33, 0.85, 0.8, 0.95, 0.5),
  greatsword('Greatsword', 44, 1.5, 1.35, 1.25, 0.55),
  axe('Axe', 34, 1.3, 1.2, 1.0, 0.6),
  hammer('Hammer', 34, 1.7, 1.5, 1.05, 1.0),
  spear('Spear', 52, 1.0, 0.9, 1.5, 0.18);

  const WeaponType(this.label, this.length, this.damageMult, this.cooldownMult,
      this.rangeMult, this._arc);
  final String label;

  /// Drawn length in pixels from the grip.
  final double length;
  final double damageMult;
  final double cooldownMult;
  final double rangeMult;
  final double _arc;

  /// Half swing arc in radians (hammer = full circle slam).
  double get arcHalf => math.pi * _arc;
}

/// Elemental affinity: changes the look and adds an on-hit effect.
enum WeaponElement {
  none('', Color(0xFFE6F2FF), ''),
  fire('Fire', Color(0xFFFF7A2E), 'Burns enemies over time'),
  ice('Ice', Color(0xFF7FE3FF), 'Slows enemies'),
  lightning('Lightning', Color(0xFFFFF27A), 'Chains to nearby enemies'),
  holy('Holy', Color(0xFFFFF1B0), 'Heals you on hit');

  const WeaponElement(this.label, this.color, this.effect);
  final String label;
  final Color color;
  final String effect;
}

/// Rage skills: every weapon has its own.
enum WeaponSkill {
  swordWave('Sword Wave', 'Launches a piercing energy wave'),
  bladeStorm('Blade Storm', 'Spins, slashing everything around'),
  piercingDash('Piercing Dash', 'Dashes through enemies, untouchable'),
  whirlwind('Whirlwind', 'Axes whirl around you'),
  worldSplitter('World Splitter', 'Tears the ground open in a line'),
  goldenDragon('Golden Dragon', 'Summons a dragon that tears through foes'),
  earthquake('Earthquake', 'Three quakes that stun a huge area'),
  glacialPrison('Glacial Prison', 'Rings of ice freeze everything nearby'),
  frostBarrage('Frost Barrage', 'Fires a fan of piercing ice lances'),
  thunderFlash('Thunder Flash', 'Blink between enemies as lightning'),
  phoenixStrike('Phoenix Strike', 'A phoenix burns a path and explodes'),
  thunderstorm('Thunderstorm', 'Calls a storm of lightning bolts'),
  meteorFall('Meteor Fall', 'Meteors crash down on your enemies'),
  swordRain('Divine Sword Rain', 'Swords of light rain from heaven'),
  heavensJudgment("Heaven's Judgment", 'A giant hammer smites the land');

  const WeaponSkill(this.label, this.info);
  final String label;
  final String info;
}

class WeaponDef {
  const WeaponDef({
    required this.id,
    required this.name,
    required this.type,
    required this.rarity,
    required this.blade,
    required this.skill,
    this.element = WeaponElement.none,
    this.critBonus = 0,
  });

  final String id;
  final String name;
  final WeaponType type;
  final WeaponRarity rarity;
  final WeaponElement element;
  final Color blade;
  final WeaponSkill skill;
  final double critBonus;

  double get damageMult => rarity.damageMult * type.damageMult;
  Color get fxColor =>
      element == WeaponElement.none ? rarity.color : element.color;
}

class Weapons {
  static const _steel = Color(0xFFB9C2CC);
  static const _bright = Color(0xFFEAF1F8);
  static const _gold = Color(0xFFFFD35A);

  static const ironSword = WeaponDef(
      id: 'iron_sword',
        skill: WeaponSkill.swordWave,
      name: 'Iron Sword',
      type: WeaponType.sword,
      rarity: WeaponRarity.common,
      blade: _steel);

  static const all = <WeaponDef>[
    ironSword,
    // Silver
    WeaponDef(
        id: 'steel_saber',
        skill: WeaponSkill.bladeStorm,
        name: 'Steel Saber',
        type: WeaponType.saber,
        rarity: WeaponRarity.silver,
        blade: _bright,
        critBonus: 0.05),
    WeaponDef(
        id: 'hunter_spear',
        skill: WeaponSkill.piercingDash,
        name: 'Hunter Spear',
        type: WeaponType.spear,
        rarity: WeaponRarity.silver,
        blade: _bright),
    WeaponDef(
        id: 'war_axe',
        skill: WeaponSkill.whirlwind,
        name: 'War Axe',
        type: WeaponType.axe,
        rarity: WeaponRarity.silver,
        blade: _bright),
    // Gold
    WeaponDef(
        id: 'royal_greatsword',
        skill: WeaponSkill.worldSplitter,
        name: 'Royal Greatsword',
        type: WeaponType.greatsword,
        rarity: WeaponRarity.gold,
        blade: _gold),
    WeaponDef(
        id: 'golden_saber',
        skill: WeaponSkill.goldenDragon,
        name: 'Golden Dragon Saber',
        type: WeaponType.saber,
        rarity: WeaponRarity.gold,
        blade: _gold,
        critBonus: 0.08),
    WeaponDef(
        id: 'gilded_hammer',
        skill: WeaponSkill.earthquake,
        name: 'Gilded Warhammer',
        type: WeaponType.hammer,
        rarity: WeaponRarity.gold,
        blade: _gold),
    // Diamond
    WeaponDef(
        id: 'frost_hammer',
        skill: WeaponSkill.glacialPrison,
        name: 'Frost Hammer',
        type: WeaponType.hammer,
        rarity: WeaponRarity.diamond,
        element: WeaponElement.ice,
        blade: Color(0xFFBFEFFF)),
    WeaponDef(
        id: 'glacier_spear',
        skill: WeaponSkill.frostBarrage,
        name: 'Glacier Spear',
        type: WeaponType.spear,
        rarity: WeaponRarity.diamond,
        element: WeaponElement.ice,
        blade: Color(0xFFBFEFFF)),
    WeaponDef(
        id: 'storm_saber',
        skill: WeaponSkill.thunderFlash,
        name: 'Storm Saber',
        type: WeaponType.saber,
        rarity: WeaponRarity.diamond,
        element: WeaponElement.lightning,
        blade: Color(0xFFDDE8FF),
        critBonus: 0.1),
    // Legendary
    WeaponDef(
        id: 'flame_sword',
        skill: WeaponSkill.phoenixStrike,
        name: 'Blazing Flame Sword',
        type: WeaponType.sword,
        rarity: WeaponRarity.legendary,
        element: WeaponElement.fire,
        blade: Color(0xFFFFB45A),
        critBonus: 0.1),
    WeaponDef(
        id: 'thunder_axe',
        skill: WeaponSkill.thunderstorm,
        name: 'Thunder Axe',
        type: WeaponType.axe,
        rarity: WeaponRarity.legendary,
        element: WeaponElement.lightning,
        blade: Color(0xFFE8ECFF)),
    WeaponDef(
        id: 'inferno_greatsword',
        skill: WeaponSkill.meteorFall,
        name: 'Inferno Greatsword',
        type: WeaponType.greatsword,
        rarity: WeaponRarity.legendary,
        element: WeaponElement.fire,
        blade: Color(0xFFFF9A4A)),
    // Divine
    WeaponDef(
        id: 'heavens_blade',
        skill: WeaponSkill.swordRain,
        name: "Heaven's Blade",
        type: WeaponType.greatsword,
        rarity: WeaponRarity.divine,
        element: WeaponElement.holy,
        blade: Color(0xFFFFFBE8),
        critBonus: 0.15),
    WeaponDef(
        id: 'judgment_hammer',
        skill: WeaponSkill.heavensJudgment,
        name: 'Hammer of Judgment',
        type: WeaponType.hammer,
        rarity: WeaponRarity.divine,
        element: WeaponElement.holy,
        blade: Color(0xFFFFFBE8),
        critBonus: 0.1),
  ];

  static List<WeaponDef> ofRarity(WeaponRarity r) =>
      [for (final w in all) if (w.rarity == r) w];

  /// Rolls a rarity by weight, then a random weapon of that tier.
  static WeaponDef rollDrop(math.Random rng) {
    final pool = ofRarity(WeaponRarity.roll(rng.nextDouble()));
    return pool[rng.nextInt(pool.length)];
  }
}
