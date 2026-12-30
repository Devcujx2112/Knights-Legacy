import 'dart:ui';

import '../../game/rendering/humanoid_painter.dart';

/// TEMPORARY test boost for drop rates. Set both back to 1.0 for the real
/// balance (the per-enemy chances below are the intended values).
class DropTuning {
  static const double weaponMult = 5.0;
  static const double potionMult = 4.0;
}

/// Per-enemy drop table. Chances are 0..1 and rolled independently on death.
class DropTable {
  const DropTable({
    required this.coinChance,
    required this.coinMin,
    required this.coinMax,
    required this.weaponChance,
    required this.potionChance,
  });
  final double coinChance;
  final int coinMin;
  final int coinMax;
  final double weaponChance;
  final double potionChance;
}

/// Static definition of an enemy type.
class EnemyConfig {
  const EnemyConfig({
    required this.id,
    required this.name,
    required this.maxHp,
    required this.damage,
    required this.speed,
    required this.attackRange,
    required this.attackCooldown,
    required this.radius,
    required this.style,
    required this.drops,
    this.boss = false,
    this.shot,
    this.splitInto,
    this.moves = const [],
    this.minion,
  });

  final String id;
  final String name;
  final double maxHp;
  final double damage;
  final double speed;
  final double attackRange;
  final double attackCooldown;
  final double radius;
  final HumanoidStyle style;
  final DropTable drops;

  /// Bosses have phases, a telegraphed slam and summon minions.
  final bool boss;

  /// Ranged enemies fire this instead of hitting; [attackRange] is how far.
  final ShotKind? shot;

  /// Id of the smaller enemy left behind on death (two of them).
  final String? splitInto;

  /// Boss skills, used in turn.
  final List<BossMove> moves;

  /// Id of the enemy a boss calls for help.
  final String? minion;
}

enum BossMove {
  slam('Earthbreaker'),
  charge('Charge'),
  ring('Nova'),
  spiral('Spiral'),
  fan('Volley'),
  blink('Shadow Step'),
  burrow('Burrow'),
  rain('Cataclysm'),
  lines('Rupture'),
  beams('Judgment'),
  summon('War Cry');

  const BossMove(this.label);
  final String label;
}

enum ShotKind { arrow, venom, shadow, fire, ice, sand, light }

class EnemyConfigs {
  // ---- Forgotten Forest --------------------------------------------
  static const goblin = EnemyConfig(
    id: 'goblin',
    name: 'Goblin',
    maxHp: 28,
    damage: 4,
    speed: 105,
    attackRange: 8,
    attackCooldown: 0.7,
    radius: 12,
    style: HumanoidStyle(
      head: HeadKind.goblin,
      skin: Color(0xFF7CC257),
      torso: Color(0xFF7A5230),
      trim: Color(0xFF4A2F18),
      legs: Color(0xFF5C3D22),
      scale: 0.8,
      weaponLength: 18,
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const wolf = EnemyConfig(
    id: 'wolf',
    name: 'Dire Wolf',
    maxHp: 38,
    damage: 8,
    speed: 140,
    attackRange: 10,
    attackCooldown: 0.9,
    radius: 15,
    style: HumanoidStyle(
      head: HeadKind.wolf,
      skin: Color(0xFF7A6248),
      torso: Color(0xFF7A6248),
      trim: Color(0xFFFFB02E),
      legs: Color(0xFF5E4A36),
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const shaman = EnemyConfig(
    id: 'shaman',
    name: 'Goblin Shaman',
    maxHp: 34,
    damage: 8,
    speed: 62,
    attackRange: 140,
    attackCooldown: 2.4,
    radius: 13,
    shot: ShotKind.venom,
    style: HumanoidStyle(
      head: HeadKind.goblin,
      skin: Color(0xFF8FCB5A),
      torso: Color(0xFF2F6B3A),
      trim: Color(0xFFF2C14E),
      legs: Color(0xFF5C3D22),
      held: HeldKind.staff,
      robe: true,
      hat: true,
      scale: 0.85,
      weaponColor: Color(0xFF7CFF6B),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const mushroom = EnemyConfig(
    id: 'mushroom',
    name: 'Spore Cap',
    maxHp: 70,
    damage: 9,
    speed: 48,
    attackRange: 8,
    attackCooldown: 1.3,
    radius: 15,
    style: HumanoidStyle(
      head: HeadKind.mushroom,
      skin: Color(0xFFF1E3C6),
      torso: Color(0xFFC4453A),
      trim: Color(0xFFFFF3D0),
      legs: Color(0xFFD9C6A0),
      scale: 1.1,
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const orc = EnemyConfig(
    id: 'orc',
    name: 'Orc Brute',
    maxHp: 125,
    damage: 14,
    speed: 55,
    attackRange: 14,
    attackCooldown: 1.4,
    radius: 19,
    style: HumanoidStyle(
      head: HeadKind.orc,
      skin: Color(0xFF4F8F45),
      torso: Color(0xFF5B4636),
      trim: Color(0xFF2E221A),
      legs: Color(0xFF3B2D24),
      scale: 1.3,
      pauldrons: true,
      weaponColor: Color(0xFF8D949E),
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.18,
        potionChance: 0.14),
  );

  // ---- Dark Castle -------------------------------------------------
  static const skeleton = EnemyConfig(
    id: 'skeleton',
    name: 'Skeleton Warrior',
    maxHp: 42,
    damage: 6,
    speed: 72,
    attackRange: 10,
    attackCooldown: 1.0,
    radius: 14,
    style: HumanoidStyle(
      head: HeadKind.skeleton,
      skin: Color(0xFFECE6D2),
      torso: Color(0xFF3A3540),
      trim: Color(0xFFECE6D2),
      legs: Color(0xFFD8D1BC),
      weaponLength: 24,
      weaponColor: Color(0xFF9A8F80),
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const bat = EnemyConfig(
    id: 'bat',
    name: 'Cave Bat',
    maxHp: 20,
    damage: 4,
    speed: 128,
    attackRange: 6,
    attackCooldown: 0.7,
    radius: 11,
    style: HumanoidStyle(
      head: HeadKind.bat,
      skin: Color(0xFF6B3F7A),
      torso: Color(0xFF43264F),
      trim: Color(0xFFFFE04A),
      legs: Color(0xFF43264F),
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const archer = EnemyConfig(
    id: 'archer',
    name: 'Skeleton Archer',
    maxHp: 32,
    damage: 7,
    speed: 68,
    attackRange: 150,
    attackCooldown: 2.0,
    radius: 13,
    shot: ShotKind.arrow,
    style: HumanoidStyle(
      head: HeadKind.skeleton,
      skin: Color(0xFFE4DEC8),
      torso: Color(0xFF4A2F55),
      trim: Color(0xFFB98A4A),
      legs: Color(0xFFD8D1BC),
      held: HeldKind.bow,
      quiver: true,
      weaponColor: Color(0xFFB07A3C),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const ghost = EnemyConfig(
    id: 'ghost',
    name: 'Restless Ghost',
    maxHp: 55,
    damage: 9,
    speed: 82,
    attackRange: 8,
    attackCooldown: 1.0,
    radius: 14,
    style: HumanoidStyle(
      head: HeadKind.ghost,
      skin: Color(0xFFBFE8FF),
      torso: Color(0xFF8FC7F0),
      trim: Color(0xFF5B8CFF),
      legs: Color(0xFF8FC7F0),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const darkKnight = EnemyConfig(
    id: 'dark_knight',
    name: 'Dark Knight',
    maxHp: 165,
    damage: 16,
    speed: 70,
    attackRange: 12,
    attackCooldown: 1.1,
    radius: 17,
    style: HumanoidStyle(
      head: HeadKind.knight,
      skin: Color(0xFFB9A8C8),
      torso: Color(0xFF2B2738),
      trim: Color(0xFF8A2BE2),
      legs: Color(0xFF1C1926),
      cape: Color(0xFF4B1D7A),
      helm: Color(0xFF3A3548),
      horns: true,
      pauldrons: true,
      shield: true,
      scale: 1.15,
      weaponColor: Color(0xFFB79CFF),
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.18,
        potionChance: 0.14),
  );

  // ---- Burning Desert ----------------------------------------------
  static const scarab = EnemyConfig(
    id: 'scarab',
    name: 'Scarab',
    maxHp: 24,
    damage: 5,
    speed: 135,
    attackRange: 6,
    attackCooldown: 0.8,
    radius: 11,
    style: HumanoidStyle(
      head: HeadKind.spider,
      skin: Color(0xFF2E8C86),
      torso: Color(0xFF1F6A66),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFF14403D),
      scale: 0.8,
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const mummy = EnemyConfig(
    id: 'mummy',
    name: 'Mummy',
    maxHp: 80,
    damage: 10,
    speed: 48,
    attackRange: 10,
    attackCooldown: 1.3,
    radius: 15,
    style: HumanoidStyle(
      head: HeadKind.mummy,
      skin: Color(0xFFE5D6AE),
      torso: Color(0xFFCDBB8E),
      trim: Color(0xFF8A7650),
      legs: Color(0xFFB9A77C),
      held: HeldKind.none,
      scale: 1.05,
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const duneArcher = EnemyConfig(
    id: 'dune_archer',
    name: 'Dune Archer',
    maxHp: 40,
    damage: 9,
    speed: 72,
    attackRange: 150,
    attackCooldown: 2.0,
    radius: 13,
    shot: ShotKind.sand,
    style: HumanoidStyle(
      head: HeadKind.knight,
      skin: Color(0xFFC98F5E),
      torso: Color(0xFFB5562F),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFF8A5A2B),
      helm: Color(0xFFE8D9A8),
      cape: Color(0xFFB5362F),
      held: HeldKind.bow,
      quiver: true,
      weaponColor: Color(0xFF7A4A22),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const scorpion = EnemyConfig(
    id: 'scorpion',
    name: 'Sand Scorpion',
    maxHp: 70,
    damage: 11,
    speed: 96,
    attackRange: 14,
    attackCooldown: 1.1,
    radius: 17,
    style: HumanoidStyle(
      head: HeadKind.scorpion,
      skin: Color(0xFFC97B2E),
      torso: Color(0xFFA65F22),
      trim: Color(0xFFFF4B2E),
      legs: Color(0xFF7A4418),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const sandGolem = EnemyConfig(
    id: 'sand_golem',
    name: 'Sand Golem',
    maxHp: 220,
    damage: 18,
    speed: 40,
    attackRange: 14,
    attackCooldown: 1.8,
    radius: 22,
    style: HumanoidStyle(
      head: HeadKind.golem,
      skin: Color(0xFFC9A261),
      torso: Color(0xFFD8B675),
      trim: Color(0xFFFFF08A),
      legs: Color(0xFFA8854B),
      scale: 1.1,
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.18,
        potionChance: 0.14),
  );

  // ---- Frozen Kingdom ----------------------------------------------
  static const frostWolf = EnemyConfig(
    id: 'frost_wolf',
    name: 'Frost Wolf',
    maxHp: 46,
    damage: 9,
    speed: 145,
    attackRange: 10,
    attackCooldown: 0.9,
    radius: 15,
    style: HumanoidStyle(
      head: HeadKind.wolf,
      skin: Color(0xFFDCEFFA),
      torso: Color(0xFFBFDDF0),
      trim: Color(0xFF3BC8FF),
      legs: Color(0xFF93BBD6),
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const iceSlime = EnemyConfig(
    id: 'ice_slime',
    name: 'Ice Slime',
    maxHp: 60,
    damage: 8,
    speed: 52,
    attackRange: 6,
    attackCooldown: 1.1,
    radius: 15,
    splitInto: 'slimeling_ice',
    style: HumanoidStyle(
      head: HeadKind.slime,
      skin: Color(0xFF9BE4FF),
      torso: Color(0xFF9BE4FF),
      trim: Color(0xFF9BE4FF),
      legs: Color(0xFF9BE4FF),
      scale: 1.15,
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const iceWitch = EnemyConfig(
    id: 'ice_witch',
    name: 'Ice Witch',
    maxHp: 46,
    damage: 10,
    speed: 58,
    attackRange: 155,
    attackCooldown: 2.5,
    radius: 13,
    shot: ShotKind.ice,
    style: HumanoidStyle(
      head: HeadKind.knight,
      skin: Color(0xFFE6F4FF),
      torso: Color(0xFF2F6FA8),
      trim: Color(0xFFBFF0FF),
      legs: Color(0xFF1F4C78),
      helm: Color(0xFF2F6FA8),
      held: HeldKind.staff,
      robe: true,
      hat: true,
      weaponColor: Color(0xFF9BEBFF),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const frozenWarrior = EnemyConfig(
    id: 'frozen_warrior',
    name: 'Frozen Warrior',
    maxHp: 130,
    damage: 13,
    speed: 62,
    attackRange: 12,
    attackCooldown: 1.2,
    radius: 16,
    style: HumanoidStyle(
      head: HeadKind.skeleton,
      skin: Color(0xFFBFE6F5),
      torso: Color(0xFF35688C),
      trim: Color(0xFFE4F8FF),
      legs: Color(0xFF9CC9DE),
      helm: Color(0xFF7FB8D8),
      shield: true,
      pauldrons: true,
      scale: 1.1,
      weaponColor: Color(0xFFBFEFFF),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const yeti = EnemyConfig(
    id: 'yeti',
    name: 'Yeti',
    maxHp: 250,
    damage: 19,
    speed: 52,
    attackRange: 16,
    attackCooldown: 1.6,
    radius: 21,
    style: HumanoidStyle(
      head: HeadKind.yeti,
      skin: Color(0xFF9CC4E0),
      torso: Color(0xFFF1F8FF),
      trim: Color(0xFF7FB2D6),
      legs: Color(0xFFD6EAF7),
      held: HeldKind.none,
      scale: 1.35,
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.18,
        potionChance: 0.14),
  );

  // ---- Demon World -------------------------------------------------
  static const hellHound = EnemyConfig(
    id: 'hell_hound',
    name: 'Hell Hound',
    maxHp: 56,
    damage: 11,
    speed: 150,
    attackRange: 10,
    attackCooldown: 0.85,
    radius: 15,
    style: HumanoidStyle(
      head: HeadKind.wolf,
      skin: Color(0xFF3A1210),
      torso: Color(0xFF4A1612),
      trim: Color(0xFFFFC02E),
      legs: Color(0xFF2A0C0A),
      scale: 1.1,
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const demon = EnemyConfig(
    id: 'demon',
    name: 'Demon',
    maxHp: 95,
    damage: 12,
    speed: 118,
    attackRange: 10,
    attackCooldown: 0.8,
    radius: 14,
    style: HumanoidStyle(
      head: HeadKind.demon,
      skin: Color(0xFFD23A2E),
      torso: Color(0xFF5A1414),
      trim: Color(0xFF1E0A0A),
      legs: Color(0xFF3A0E0E),
      wings: true,
      weaponLength: 24,
      weaponColor: Color(0xFFFF8A3D),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const imp = EnemyConfig(
    id: 'imp',
    name: 'Fire Imp',
    maxHp: 40,
    damage: 9,
    speed: 98,
    attackRange: 130,
    attackCooldown: 2.0,
    radius: 12,
    shot: ShotKind.fire,
    style: HumanoidStyle(
      head: HeadKind.demon,
      skin: Color(0xFFF2663A),
      torso: Color(0xFF8A1F14),
      trim: Color(0xFFFFC04A),
      legs: Color(0xFF5A1410),
      held: HeldKind.staff,
      wings: true,
      scale: 0.8,
      weaponColor: Color(0xFFFF9A2E),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const lavaSlime = EnemyConfig(
    id: 'lava_slime',
    name: 'Lava Slime',
    maxHp: 78,
    damage: 11,
    speed: 58,
    attackRange: 6,
    attackCooldown: 1.0,
    radius: 15,
    splitInto: 'slimeling_lava',
    style: HumanoidStyle(
      head: HeadKind.slime,
      skin: Color(0xFFFF7A2E),
      torso: Color(0xFFFF7A2E),
      trim: Color(0xFFFF7A2E),
      legs: Color(0xFFFF7A2E),
      scale: 1.2,
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const magmaGolem = EnemyConfig(
    id: 'magma_golem',
    name: 'Magma Golem',
    maxHp: 270,
    damage: 21,
    speed: 42,
    attackRange: 14,
    attackCooldown: 1.8,
    radius: 22,
    style: HumanoidStyle(
      head: HeadKind.golem,
      skin: Color(0xFF3A2420),
      torso: Color(0xFF4A2E28),
      trim: Color(0xFFFF5A1F),
      legs: Color(0xFF2E1C18),
      scale: 1.2,
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.18,
        potionChance: 0.14),
  );

  // ---- Divine Realm ------------------------------------------------
  static const wisp = EnemyConfig(
    id: 'wisp',
    name: 'Light Wisp',
    maxHp: 40,
    damage: 9,
    speed: 135,
    attackRange: 6,
    attackCooldown: 0.8,
    radius: 11,
    style: HumanoidStyle(
      head: HeadKind.ghost,
      skin: Color(0xFFFFF6C2),
      torso: Color(0xFFFFE89A),
      trim: Color(0xFFFF9A2E),
      legs: Color(0xFFFFE89A),
      scale: 0.75,
    ),
    drops: DropTable(
        coinChance: 0.8,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.05,
        potionChance: 0.04),
  );
  static const seraphArcher = EnemyConfig(
    id: 'seraph_archer',
    name: 'Seraph Archer',
    maxHp: 52,
    damage: 12,
    speed: 76,
    attackRange: 160,
    attackCooldown: 1.9,
    radius: 13,
    shot: ShotKind.light,
    style: HumanoidStyle(
      head: HeadKind.knight,
      skin: Color(0xFFFFE3C0),
      torso: Color(0xFFF4EFDD),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFFCFC6A6),
      helm: Color(0xFFFFE08A),
      wings: true,
      held: HeldKind.bow,
      weaponColor: Color(0xFFFFD35A),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const voidPriest = EnemyConfig(
    id: 'void_priest',
    name: 'Void Priest',
    maxHp: 62,
    damage: 13,
    speed: 58,
    attackRange: 160,
    attackCooldown: 2.4,
    radius: 14,
    shot: ShotKind.shadow,
    style: HumanoidStyle(
      head: HeadKind.shadow,
      skin: Color(0xFF241A45),
      torso: Color(0xFFE9E2C8),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFFCFC6A6),
      held: HeldKind.staff,
      robe: true,
      weaponColor: Color(0xFFFFE08A),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const fallenAngel = EnemyConfig(
    id: 'fallen_angel',
    name: 'Fallen Angel',
    maxHp: 120,
    damage: 15,
    speed: 110,
    attackRange: 12,
    attackCooldown: 0.9,
    radius: 15,
    style: HumanoidStyle(
      head: HeadKind.shadow,
      skin: Color(0xFF3A2A6A),
      torso: Color(0xFFEDE6C8),
      trim: Color(0xFFB667FF),
      legs: Color(0xFF2A1F4A),
      wings: true,
      weaponColor: Color(0xFFD9C4FF),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 2,
        coinMax: 5,
        weaponChance: 0.07,
        potionChance: 0.06),
  );
  static const templeGuardian = EnemyConfig(
    id: 'temple_guardian',
    name: 'Temple Guardian',
    maxHp: 290,
    damage: 22,
    speed: 44,
    attackRange: 16,
    attackCooldown: 1.7,
    radius: 22,
    style: HumanoidStyle(
      head: HeadKind.golem,
      skin: Color(0xFFE9E2C8),
      torso: Color(0xFFF4EFDD),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFFC9BE96),
      scale: 1.2,
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.18,
        potionChance: 0.14),
  );

  // ---- Split offspring ---------------------------------------------
  static const slimelingIce = EnemyConfig(
    id: 'slimeling_ice',
    name: 'Ice Slimeling',
    maxHp: 18,
    damage: 4,
    speed: 84,
    attackRange: 4,
    attackCooldown: 0.9,
    radius: 9,
    style: HumanoidStyle(
      head: HeadKind.slime,
      skin: Color(0xFFD4F4FF),
      torso: Color(0xFFD4F4FF),
      trim: Color(0xFFD4F4FF),
      legs: Color(0xFFD4F4FF),
      scale: 0.65,
    ),
    drops: DropTable(
        coinChance: 0.3,
        coinMin: 1,
        coinMax: 1,
        weaponChance: 0.0,
        potionChance: 0.01),
  );
  static const slimelingLava = EnemyConfig(
    id: 'slimeling_lava',
    name: 'Lava Slimeling',
    maxHp: 18,
    damage: 4,
    speed: 84,
    attackRange: 4,
    attackCooldown: 0.9,
    radius: 9,
    style: HumanoidStyle(
      head: HeadKind.slime,
      skin: Color(0xFFFFB45A),
      torso: Color(0xFFFFB45A),
      trim: Color(0xFFFFB45A),
      legs: Color(0xFFFFB45A),
      scale: 0.65,
    ),
    drops: DropTable(
        coinChance: 0.3,
        coinMin: 1,
        coinMax: 1,
        weaponChance: 0.0,
        potionChance: 0.01),
  );

  // ---- Bosses ------------------------------------------------------
  static const _bossDrops = DropTable(
      coinChance: 1.0,
      coinMin: 40,
      coinMax: 70,
      weaponChance: 1.0,
      potionChance: 1.0);

  static EnemyConfig _boss(String id, String name, HumanoidStyle style,
          {required List<BossMove> moves,
          required String minion,
          double hp = 1200,
          double damage = 22,
          double speed = 62,
          double radius = 34}) =>
      EnemyConfig(
        id: id,
        name: name,
        maxHp: hp,
        damage: damage,
        speed: speed,
        attackRange: 22,
        attackCooldown: 1.2,
        radius: radius,
        style: style,
        drops: _bossDrops,
        boss: true,
        moves: moves,
        minion: minion,
      );

  static final orcWarlord = _boss(
      'orc_warlord',
      'Orc Warlord',
      const HumanoidStyle(
      head: HeadKind.orc,
      skin: Color(0xFF3F7A36),
      torso: Color(0xFF6B2A1E),
      trim: Color(0xFFD4A82A),
      legs: Color(0xFF3B2D24),
      cape: Color(0xFF7A1F1F),
      pauldrons: true,
      scale: 2.3,
      weaponLength: 36,
      weaponColor: Color(0xFFC9CED6),
    ),
      moves: const [BossMove.charge, BossMove.slam, BossMove.summon],
      minion: 'goblin',
      hp: 1100,
      damage: 20,
      speed: 62,
      radius: 34);

  static final darkLord = _boss(
      'dark_lord',
      'Dark Lord',
      const HumanoidStyle(
      head: HeadKind.knight,
      skin: Color(0xFFB9A8C8),
      torso: Color(0xFF1E1A2B),
      trim: Color(0xFFB667FF),
      legs: Color(0xFF14111D),
      cape: Color(0xFF5B21B6),
      helm: Color(0xFF2A2538),
      horns: true,
      shield: true,
      pauldrons: true,
      scale: 2.3,
      weaponLength: 38,
      weaponColor: Color(0xFFD0B3FF),
    ),
      moves: const [BossMove.blink, BossMove.ring, BossMove.summon],
      minion: 'skeleton',
      hp: 1600,
      damage: 22,
      speed: 66,
      radius: 34);

  static final scorpionKing = _boss(
      'scorpion_king',
      'Scorpion King',
      const HumanoidStyle(
      head: HeadKind.scorpion,
      skin: Color(0xFFB8441F),
      torso: Color(0xFF8F2F14),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFF5E2410),
      scale: 2.6,
    ),
      moves: const [BossMove.burrow, BossMove.lines, BossMove.fan],
      minion: 'scarab',
      hp: 2000,
      damage: 24,
      speed: 76,
      radius: 44);

  static final frostGiant = _boss(
      'frost_giant',
      'Frost Giant',
      const HumanoidStyle(
      head: HeadKind.yeti,
      skin: Color(0xFF6FA8CC),
      torso: Color(0xFFCDE8F8),
      trim: Color(0xFF3BC8FF),
      legs: Color(0xFF9CC4E0),
      cape: Color(0xFF2F6FA8),
      held: HeldKind.none,
      horns: true,
      pauldrons: true,
      scale: 2.5,
    ),
      moves: const [BossMove.lines, BossMove.rain, BossMove.slam],
      minion: 'frost_wolf',
      hp: 2500,
      damage: 28,
      speed: 54,
      radius: 40);

  static final demonLord = _boss(
      'demon_lord',
      'Demon Lord',
      const HumanoidStyle(
      head: HeadKind.demon,
      skin: Color(0xFFE0362A),
      torso: Color(0xFF3A0A0A),
      trim: Color(0xFFFFB02E),
      legs: Color(0xFF240606),
      cape: Color(0xFF1A0505),
      wings: true,
      pauldrons: true,
      scale: 2.5,
      weaponLength: 40,
      weaponColor: Color(0xFFFF7A2E),
    ),
      moves: const [BossMove.rain, BossMove.ring, BossMove.charge],
      minion: 'imp',
      hp: 3000,
      damage: 30,
      speed: 72,
      radius: 34);

  static final fallenSeraph = _boss(
      'fallen_seraph',
      'Fallen Seraph',
      const HumanoidStyle(
      head: HeadKind.shadow,
      skin: Color(0xFF3A2A6A),
      torso: Color(0xFFEDE6C8),
      trim: Color(0xFFFFD35A),
      legs: Color(0xFF2A1F4A),
      cape: Color(0xFFF6F2E4),
      wings: true,
      pauldrons: true,
      scale: 2.5,
      weaponLength: 42,
      weaponColor: Color(0xFFFFF6C2),
    ),
      moves: const [BossMove.beams, BossMove.spiral, BossMove.rain],
      minion: 'wisp',
      hp: 3600,
      damage: 34,
      speed: 80,
      radius: 34);

  static const all = <EnemyConfig>[
    goblin,
    wolf,
    shaman,
    mushroom,
    orc,
    skeleton,
    bat,
    archer,
    ghost,
    darkKnight,
    scarab,
    mummy,
    duneArcher,
    scorpion,
    sandGolem,
    frostWolf,
    iceSlime,
    iceWitch,
    frozenWarrior,
    yeti,
    hellHound,
    demon,
    imp,
    lavaSlime,
    magmaGolem,
    wisp,
    seraphArcher,
    voidPriest,
    fallenAngel,
    templeGuardian,
    slimelingIce,
    slimelingLava,
  ];

  static EnemyConfig byId(String id) =>
      all.firstWhere((e) => e.id == id, orElse: () => skeleton);
}
