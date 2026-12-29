import 'dart:ui';

import '../../game/rendering/humanoid_painter.dart';

/// Playable hero: its look, price in gold and stat multipliers.
class CharacterDef {
  const CharacterDef({
    required this.id,
    required this.name,
    required this.title,
    required this.price,
    required this.style,
    required this.accent,
    this.hp = 1,
    this.damage = 1,
    this.attackSpeed = 1,
    this.moveSpeed = 1,
    this.crit = 0,
  });

  final String id;
  final String name;
  final String title;
  final int price;
  final HumanoidStyle style;
  final Color accent;
  final double hp;
  final double damage;
  final double attackSpeed;
  final double moveSpeed;
  final double crit;
}

class Heroes {
  static const knight = CharacterDef(
    id: 'knight',
    name: 'Knight',
    title: 'Balanced defender of the realm',
    price: 0,
    accent: Color(0xFF8FA4C8),
    style: HumanoidStyle(
      head: HeadKind.knight,
      skin: Color(0xFFF2C9A0),
      torso: Color(0xFF8FA4C8),
      trim: Color(0xFF3D4D73),
      legs: Color(0xFF5A6B8F),
      cape: Color(0xFFB3202A),
      shield: true,
      scale: 1.05,
    ),
  );

  static const all = <CharacterDef>[
    knight,
    CharacterDef(
      id: 'dark_knight',
      name: 'Dark Knight',
      title: 'Hits harder, feared by all',
      price: 300,
      accent: Color(0xFF9B5CFF),
      damage: 1.2,
      crit: 0.05,
      style: HumanoidStyle(
        head: HeadKind.knight,
        skin: Color(0xFFD9B79A),
        torso: Color(0xFF2E2A3A),
        trim: Color(0xFF7A3FD1),
        legs: Color(0xFF1F1C29),
        cape: Color(0xFF5B21B6),
        helm: Color(0xFF3B3648),
        horns: true,
        shield: true,
        scale: 1.08,
      ),
    ),
    CharacterDef(
      id: 'paladin',
      name: 'Paladin',
      title: 'Blessed armour, great vitality',
      price: 800,
      accent: Color(0xFFFFE08A),
      hp: 1.4,
      damage: 1.05,
      style: HumanoidStyle(
        head: HeadKind.knight,
        skin: Color(0xFFF2C9A0),
        torso: Color(0xFFF1EEE4),
        trim: Color(0xFFD4A82A),
        legs: Color(0xFFCFC9B8),
        cape: Color(0xFF2F6FD0),
        helm: Color(0xFFF6E7B0),
        shield: true,
        scale: 1.1,
      ),
    ),
    CharacterDef(
      id: 'berserker',
      name: 'Berserker',
      title: 'Reckless fury, lightning-fast blows',
      price: 1500,
      accent: Color(0xFFFF5A3C),
      hp: 0.9,
      damage: 1.15,
      attackSpeed: 1.35,
      moveSpeed: 1.1,
      style: HumanoidStyle(
        head: HeadKind.knight,
        skin: Color(0xFFE0A77A),
        torso: Color(0xFF8C2F22),
        trim: Color(0xFF3A1A12),
        legs: Color(0xFF5A3A28),
        helm: Color(0xFF8D949E),
        horns: true,
        scale: 1.12,
      ),
    ),
    CharacterDef(
      id: 'holy_guardian',
      name: 'Holy Guardian',
      title: 'Unbreakable wall of light',
      price: 3000,
      accent: Color(0xFF7FE3FF),
      hp: 1.8,
      damage: 1.15,
      style: HumanoidStyle(
        head: HeadKind.knight,
        skin: Color(0xFFF2C9A0),
        torso: Color(0xFFBFE9F5),
        trim: Color(0xFFFFD35A),
        legs: Color(0xFF8FC4D6),
        cape: Color(0xFFF6F2E4),
        helm: Color(0xFFFFE9A8),
        shield: true,
        scale: 1.15,
      ),
    ),
    CharacterDef(
      id: 'dragon_knight',
      name: 'Dragon Knight',
      title: 'Might of dragons in every strike',
      price: 6000,
      accent: Color(0xFFFF7A2E),
      hp: 1.3,
      damage: 1.45,
      attackSpeed: 1.1,
      moveSpeed: 1.1,
      crit: 0.1,
      style: HumanoidStyle(
        head: HeadKind.knight,
        skin: Color(0xFFE8B98E),
        torso: Color(0xFF7A1F1F),
        trim: Color(0xFFFFB02E),
        legs: Color(0xFF3A1414),
        cape: Color(0xFF1F5A3A),
        helm: Color(0xFF9B2A2A),
        horns: true,
        shield: true,
        scale: 1.15,
      ),
    ),
  ];

  static CharacterDef byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => knight);
}
