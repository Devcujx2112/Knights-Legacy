import 'dart:math' as math;
import 'dart:ui';

/// Rarity tiers: how fancy a weapon looks. Power mostly comes from stars and
/// from matching the element to the realm, so the damage steps are small.
enum WeaponRarity {
  common('Common', Color(0xFFB9C2CC), 1.0),
  silver('Silver', Color(0xFFE8EEF5), 1.1),
  gold('Gold', Color(0xFFFFC94D), 1.2),
  diamond('Diamond', Color(0xFF5FE3FF), 1.3),
  legendary('Legendary', Color(0xFFFF7A2E), 1.4),
  divine('Divine', Color(0xFFFFF6C2), 1.5);

  const WeaponRarity(this.label, this.color, this.damageMult);
  final String label;
  final Color color;
  final double damageMult;
}

/// Weapon level 1..3, earned by picking up more weapons of the same element.
class Stars {
  static const int max = 3;
  static const List<double> damage = [1.0, 1.35, 1.75];
  static double mult(int stars) => damage[stars.clamp(1, max) - 1];
  static String text(int stars) => '★' * stars + '☆' * (max - stars);
}

/// Damage bonus when the element counters the realm (or Iron against a boss).
const double counterMult = 1.4;

/// Weapon families: each has its own silhouette, reach, speed and swing arc.
enum WeaponType {
  sword('Sword', 32, 1.0, 1.0, 1.0, 0.45),
  saber('Saber', 33, 0.85, 0.8, 0.95, 0.5),
  greatsword('Greatsword', 44, 1.5, 1.35, 1.25, 0.55),
  axe('Axe', 34, 1.3, 1.2, 1.0, 0.6),
  hammer('Hammer', 34, 1.7, 1.5, 1.05, 1.0),
  spear('Spear', 52, 1.0, 0.9, 1.5, 0.18),
  scythe('Scythe', 46, 1.25, 1.1, 1.3, 0.8),
  bow('Bow', 30, 0.85, 0.85, 2.7, 0.1),
  crossbow('Crossbow', 32, 1.6, 1.5, 3.0, 0.1);

  const WeaponType(this.label, this.length, this.damageMult, this.cooldownMult,
      this.rangeMult, this._arc);
  final String label;

  /// Drawn length in pixels from the grip.
  final double length;
  final double damageMult;
  final double cooldownMult;
  final double rangeMult;
  final double _arc;

  /// Shoots projectiles instead of swinging.
  bool get ranged => this == bow || this == crossbow;

  /// Enemies one bolt or arrow passes through.
  int get pierce => this == crossbow ? 3 : 1;

  /// Half swing arc in radians (hammer = full circle slam).
  double get arcHalf => math.pi * _arc;
}

/// The four elements. Each has its own play style and drop chance.
enum WeaponElement {
  iron('Iron', Color(0xFFD5DEE8), 'Fast, high crit, strong vs bosses', 40),
  ice('Ice', Color(0xFF7FE3FF), 'Slows enemies', 25),
  fire('Fire', Color(0xFFFF7A2E), 'Burns and spreads', 25),
  holy('Holy', Color(0xFFFFF1B0), 'Heals you on hit', 10);

  const WeaponElement(this.label, this.color, this.effect, this.dropWeight);
  final String label;
  final Color color;
  final String effect;
  final int dropWeight;

  // Iron's passive perks.
  double get cooldownMult => this == iron ? 0.85 : 1.0;
  double get critBonus => this == iron ? 0.10 : 0.0;
  double get rageMult => this == iron ? 1.5 : 1.0;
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
  heavensJudgment("Heaven's Judgment", 'A giant hammer smites the land'),
  arrowFan('Arrow Nova', 'Looses a ring of arrows in every direction'),
  blizzard('Blizzard', 'An ice vortex drags enemies in'),
  arrowRain('Phoenix Rain', 'Burning arrows pour from the sky'),
  starBeam('Seraph Beam', 'A beam of light sweeps all around'),
  ballista('Ballista Bolt', 'One giant bolt pierces everything'),
  bombardment('Bombardment', 'Explosive bolts hunt your enemies'),
  flamePillars('Dragon Breath', 'Pillars of flame erupt ahead'),
  soulReaper('Soul Reaper', 'Spinning scythes fly out and return');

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
    this.element = WeaponElement.iron,
    this.lightning = false,
    this.critBonus = 0,
  });

  final String id;
  final String name;
  final WeaponType type;
  final WeaponRarity rarity;
  final WeaponElement element;

  /// Iron weapons charged with lightning: hits chain to nearby enemies.
  final bool lightning;
  final Color blade;
  final WeaponSkill skill;
  final double critBonus;

  double get damageMult => rarity.damageMult * type.damageMult;
  Color get fxColor {
    if (lightning) return const Color(0xFFFFF27A);
    return element == WeaponElement.iron ? rarity.color : element.color;
  }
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
        lightning: true,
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
        lightning: true,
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
    // Ranged weapons, lances and scythes
    WeaponDef(
        id: 'hunting_bow',
        skill: WeaponSkill.arrowFan,
        name: 'Hunting Bow',
        type: WeaponType.bow,
        rarity: WeaponRarity.silver,
        critBonus: 0.05,
        blade: Color(0xFFB07A3C)),
    WeaponDef(
        id: 'frost_bow',
        skill: WeaponSkill.blizzard,
        name: 'Frostwind Bow',
        type: WeaponType.bow,
        rarity: WeaponRarity.diamond,
        element: WeaponElement.ice,
        blade: Color(0xFFBFEFFF)),
    WeaponDef(
        id: 'phoenix_bow',
        skill: WeaponSkill.arrowRain,
        name: 'Phoenix Bow',
        type: WeaponType.bow,
        rarity: WeaponRarity.legendary,
        element: WeaponElement.fire,
        critBonus: 0.1,
        blade: Color(0xFFFFB45A)),
    WeaponDef(
        id: 'seraph_bow',
        skill: WeaponSkill.starBeam,
        name: 'Seraph Bow',
        type: WeaponType.bow,
        rarity: WeaponRarity.divine,
        element: WeaponElement.holy,
        critBonus: 0.12,
        blade: Color(0xFFFFFBE8)),
    WeaponDef(
        id: 'siege_crossbow',
        skill: WeaponSkill.ballista,
        name: 'Siege Crossbow',
        type: WeaponType.crossbow,
        rarity: WeaponRarity.gold,
        blade: Color(0xFFFFD35A)),
    WeaponDef(
        id: 'dragonfire_crossbow',
        skill: WeaponSkill.bombardment,
        name: 'Dragonfire Crossbow',
        type: WeaponType.crossbow,
        rarity: WeaponRarity.legendary,
        element: WeaponElement.fire,
        blade: Color(0xFFFF9A4A)),
    WeaponDef(
        id: 'dragon_lance',
        skill: WeaponSkill.flamePillars,
        name: 'Dragon Lance',
        type: WeaponType.spear,
        rarity: WeaponRarity.legendary,
        element: WeaponElement.fire,
        critBonus: 0.08,
        blade: Color(0xFFFF9A4A)),
    WeaponDef(
        id: 'reaper_scythe',
        skill: WeaponSkill.soulReaper,
        name: 'Reaper Scythe',
        type: WeaponType.scythe,
        rarity: WeaponRarity.diamond,
        critBonus: 0.1,
        blade: Color(0xFFDDE8FF)),
  ];

  /// Rolls an element by weight, then any weapon of that element.
  static WeaponDef rollDrop(math.Random rng) {
    final total =
        WeaponElement.values.fold<int>(0, (s, e) => s + e.dropWeight);
    var x = rng.nextDouble() * total;
    var element = WeaponElement.iron;
    for (final e in WeaponElement.values) {
      x -= e.dropWeight;
      if (x < 0) {
        element = e;
        break;
      }
    }
    final pool = [for (final w in all) if (w.element == element) w];
    return pool[rng.nextInt(pool.length)];
  }
}
