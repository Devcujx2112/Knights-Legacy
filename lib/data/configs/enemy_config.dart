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
}

class EnemyConfigs {
  static const skeleton = EnemyConfig(
    id: 'skeleton',
    name: 'Skeleton Warrior',
    maxHp: 40,
    damage: 6,
    speed: 70,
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
        coinChance: 0.70,
        coinMin: 1,
        coinMax: 3,
        weaponChance: 0.06,
        potionChance: 0.05),
  );
  static const goblin = EnemyConfig(
    id: 'goblin',
    name: 'Goblin',
    maxHp: 25,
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
      weaponColor: Color(0xFFC9CED6),
    ),
    drops: DropTable(
        coinChance: 0.85,
        coinMin: 1,
        coinMax: 4,
        weaponChance: 0.04,
        potionChance: 0.04),
  );
  static const orc = EnemyConfig(
    id: 'orc',
    name: 'Orc',
    maxHp: 120,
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
      weaponLength: 30,
      weaponColor: Color(0xFF8D949E),
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 4,
        coinMax: 8,
        weaponChance: 0.18,
        potionChance: 0.15),
  );

  static const darkKnight = EnemyConfig(
    id: 'dark_knight',
    name: 'Dark Knight',
    maxHp: 160,
    damage: 16,
    speed: 75,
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
      scale: 1.15,
      weaponLength: 30,
      weaponColor: Color(0xFFB79CFF),
    ),
    drops: DropTable(
        coinChance: 1.0,
        coinMin: 5,
        coinMax: 10,
        weaponChance: 0.14,
        potionChance: 0.10),
  );
  static const demon = EnemyConfig(
    id: 'demon',
    name: 'Demon',
    maxHp: 90,
    damage: 12,
    speed: 122,
    attackRange: 10,
    attackCooldown: 0.8,
    radius: 14,
    style: HumanoidStyle(
      head: HeadKind.demon,
      skin: Color(0xFFD23A2E),
      torso: Color(0xFF5A1414),
      trim: Color(0xFF1E0A0A),
      legs: Color(0xFF3A0E0E),
      weaponLength: 24,
      weaponColor: Color(0xFFFF8A3D),
    ),
    drops: DropTable(
        coinChance: 0.9,
        coinMin: 3,
        coinMax: 7,
        weaponChance: 0.08,
        potionChance: 0.06),
  );
  static const shadow = EnemyConfig(
    id: 'shadow',
    name: 'Shadow Beast',
    maxHp: 60,
    damage: 10,
    speed: 145,
    attackRange: 8,
    attackCooldown: 0.6,
    radius: 13,
    style: HumanoidStyle(
      head: HeadKind.shadow,
      skin: Color(0xFF2A1F4A),
      torso: Color(0xFF1A1330),
      trim: Color(0xFF7B5CFF),
      legs: Color(0xFF120D22),
      scale: 0.95,
      weaponLength: 20,
      weaponColor: Color(0xFFB79CFF),
    ),
    drops: DropTable(
        coinChance: 0.9,
        coinMin: 2,
        coinMax: 6,
        weaponChance: 0.07,
        potionChance: 0.06),
  );

  static const _bossDrops = DropTable(
      coinChance: 1.0,
      coinMin: 40,
      coinMax: 70,
      weaponChance: 1.0,
      potionChance: 1.0);

  static EnemyConfig _boss(String id, String name, HumanoidStyle style,
          {double hp = 1200, double damage = 22, double speed = 62}) =>
      EnemyConfig(
        id: id,
        name: name,
        maxHp: hp,
        damage: damage,
        speed: speed,
        attackRange: 22,
        attackCooldown: 1.2,
        radius: 34,
        style: style,
        drops: _bossDrops,
        boss: true,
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
        scale: 2.3,
        weaponLength: 36,
        weaponColor: Color(0xFFC9CED6),
      ));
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
        scale: 2.3,
        weaponLength: 38,
        weaponColor: Color(0xFFD0B3FF),
      ),
      hp: 1800,
      damage: 24);
  static final sandTyrant = _boss(
      'sand_tyrant',
      'Sand Tyrant',
      const HumanoidStyle(
        head: HeadKind.orc,
        skin: Color(0xFFC9955A),
        torso: Color(0xFF8A5A2B),
        trim: Color(0xFFFFD35A),
        legs: Color(0xFF5C3D22),
        scale: 2.4,
        weaponLength: 38,
        weaponColor: Color(0xFFFFE08A),
      ),
      hp: 2000,
      damage: 26,
      speed: 70);
  static final frostGiant = _boss(
      'frost_giant',
      'Frost Giant',
      const HumanoidStyle(
        head: HeadKind.orc,
        skin: Color(0xFF8FD3F0),
        torso: Color(0xFF3F6C8C),
        trim: Color(0xFFE4F8FF),
        legs: Color(0xFF2C4A63),
        cape: Color(0xFFE4F8FF),
        scale: 2.6,
        weaponLength: 38,
        weaponColor: Color(0xFFBFEFFF),
      ),
      hp: 2400,
      damage: 28,
      speed: 56);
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
        scale: 2.5,
        weaponLength: 40,
        weaponColor: Color(0xFFFF7A2E),
      ),
      hp: 2800,
      damage: 32,
      speed: 72);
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
        scale: 2.5,
        weaponLength: 42,
        weaponColor: Color(0xFFFFF6C2),
      ),
      hp: 3400,
      damage: 36,
      speed: 80);
}
