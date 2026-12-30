import 'dart:ui';

import 'enemy_config.dart';
import 'weapon_config.dart';

enum PropKind { tree, pine, cactus, pillar, deadTree, crystal }

/// Look of a region: ground colours, decorations and props.
class MapTheme {
  const MapTheme({
    required this.shades,
    required this.tuft,
    required this.stone,
    required this.patch,
    required this.prop,
    required this.propA,
    required this.propB,
    required this.propC,
    required this.accent,
    this.flowers = false,
  });

  final List<Color> shades;
  final Color tuft;
  final Color stone;

  /// Soft light/colour blotches on the ground.
  final Color patch;
  final PropKind prop;
  final Color propA;
  final Color propB;
  final Color propC;
  final Color accent;
  final bool flowers;
}

class ChapterDef {
  const ChapterDef({
    required this.index,
    required this.name,
    required this.tagline,
    required this.theme,
    required this.enemies,
    required this.boss,
    required this.weakTo,
  });

  final int index;
  final String name;
  final String tagline;
  final MapTheme theme;

  /// Weakest first; later stages of the chapter unlock the tougher ones.
  final List<EnemyConfig> enemies;
  final EnemyConfig boss;

  /// Element that deals bonus damage in this realm.
  final WeaponElement weakTo;
}

/// One playable stage ("ải"). Difficulty comes from its global position.
class StageDef {
  const StageDef(this.chapter, this.index);

  static const int perChapter = 5;
  final ChapterDef chapter;

  /// 0..4 inside the chapter; the last one is the boss stage.
  final int index;

  int get global => chapter.index * perChapter + index;
  bool get isBoss => index == perChapter - 1;
  String get label => '${chapter.index + 1}-${index + 1}';
  int get waves => const [3, 3, 4, 4, 5][index];

  double get hpScale => 0.95 * (1 + global * 0.1);
  double get damageScale => 0.85 + global * 0.05;
  double get speedScale => 1 + (global * 0.008).clamp(0, 0.2);
  int enemiesInWave(int wave) => (9 + wave * 3 + global ~/ 3).clamp(8, 32);

  /// Gold granted for clearing the stage.
  int get reward => (40 + global * 15) * (isBoss ? 3 : 1);

  /// Enemy types available on this stage.
  List<EnemyConfig> get roster {
    final n = (3 + index).clamp(1, chapter.enemies.length);
    return chapter.enemies.sublist(0, n);
  }

  StageDef? get next =>
      global + 1 < Stages.all.length ? Stages.all[global + 1] : null;
}

class Stages {
  static final chapters = <ChapterDef>[
    ChapterDef(
      index: 0,
      name: 'Forgotten Forest',
      tagline: 'Where the legend begins',
      enemies: const [
        EnemyConfigs.goblin,
        EnemyConfigs.wolf,
        EnemyConfigs.shaman,
        EnemyConfigs.mushroom,
        EnemyConfigs.orc,
      ],
      boss: EnemyConfigs.orcWarlord,
      weakTo: WeaponElement.fire,
      theme: const MapTheme(
        shades: [
          Color(0xFF36583A),
          Color(0xFF385B3C),
          Color(0xFF345538),
          Color(0xFF395D3D)
        ],
        tuft: Color(0xFF4F7F4C),
        stone: Color(0xFF7C8588),
        patch: Color(0x0CFFF6B0),
        flowers: true,
        prop: PropKind.tree,
        propA: Color(0xFF1F4A2A),
        propB: Color(0xFF2E6A38),
        propC: Color(0xFF58964A),
        accent: Color(0xFF6FCF6A),
      ),
    ),
    ChapterDef(
      index: 1,
      name: 'Dark Castle',
      tagline: 'Cold halls of the fallen order',
      enemies: const [
        EnemyConfigs.skeleton,
        EnemyConfigs.bat,
        EnemyConfigs.archer,
        EnemyConfigs.ghost,
        EnemyConfigs.darkKnight,
      ],
      boss: EnemyConfigs.darkLord,
      weakTo: WeaponElement.holy,
      theme: const MapTheme(
        shades: [
          Color(0xFF3A3846),
          Color(0xFF3E3C4B),
          Color(0xFF363442),
          Color(0xFF413F4F)
        ],
        tuft: Color(0xFF55526A),
        stone: Color(0xFF6A677C),
        patch: Color(0x0FB48CFF),
        prop: PropKind.pillar,
        propA: Color(0xFF55526A),
        propB: Color(0xFF77738F),
        propC: Color(0xFF9B97B5),
        accent: Color(0xFFB48CFF),
      ),
    ),
    ChapterDef(
      index: 2,
      name: 'Burning Desert',
      tagline: 'Sands that swallow armies',
      enemies: const [
        EnemyConfigs.scarab,
        EnemyConfigs.mummy,
        EnemyConfigs.duneArcher,
        EnemyConfigs.scorpion,
        EnemyConfigs.sandGolem,
      ],
      boss: EnemyConfigs.scorpionKing,
      weakTo: WeaponElement.ice,
      theme: const MapTheme(
        shades: [
          Color(0xFFC79A5B),
          Color(0xFFCCA062),
          Color(0xFFC29556),
          Color(0xFFD0A566)
        ],
        tuft: Color(0xFFA9803F),
        stone: Color(0xFF9B7A52),
        patch: Color(0x12FFF0B0),
        prop: PropKind.cactus,
        propA: Color(0xFF2F6B3A),
        propB: Color(0xFF3F8A4A),
        propC: Color(0xFF6DB56A),
        accent: Color(0xFFFFB84D),
      ),
    ),
    ChapterDef(
      index: 3,
      name: 'Frozen Kingdom',
      tagline: 'A throne buried in ice',
      enemies: const [
        EnemyConfigs.frostWolf,
        EnemyConfigs.iceSlime,
        EnemyConfigs.iceWitch,
        EnemyConfigs.frozenWarrior,
        EnemyConfigs.yeti,
      ],
      boss: EnemyConfigs.frostGiant,
      weakTo: WeaponElement.fire,
      theme: const MapTheme(
        shades: [
          Color(0xFFCFE3EE),
          Color(0xFFD6E8F2),
          Color(0xFFC8DDEA),
          Color(0xFFDCECF4)
        ],
        tuft: Color(0xFF9FC2D6),
        stone: Color(0xFF8FA8B8),
        patch: Color(0x14FFFFFF),
        prop: PropKind.pine,
        propA: Color(0xFF1F4A45),
        propB: Color(0xFF2E6A62),
        propC: Color(0xFFF2FAFF),
        accent: Color(0xFF7FE3FF),
      ),
    ),
    ChapterDef(
      index: 4,
      name: 'Demon World',
      tagline: 'Fire below, no sky above',
      enemies: const [
        EnemyConfigs.hellHound,
        EnemyConfigs.demon,
        EnemyConfigs.imp,
        EnemyConfigs.lavaSlime,
        EnemyConfigs.magmaGolem,
      ],
      boss: EnemyConfigs.demonLord,
      weakTo: WeaponElement.ice,
      theme: const MapTheme(
        shades: [
          Color(0xFF3A1A1A),
          Color(0xFF3F1D1C),
          Color(0xFF351717),
          Color(0xFF44201E)
        ],
        tuft: Color(0xFF6A2A22),
        stone: Color(0xFF2A1414),
        patch: Color(0x16FF5A1F),
        prop: PropKind.deadTree,
        propA: Color(0xFF1A0E0E),
        propB: Color(0xFF2E1616),
        propC: Color(0xFFFF7A2E),
        accent: Color(0xFFFF5A3C),
      ),
    ),
    ChapterDef(
      index: 5,
      name: 'Divine Realm',
      tagline: 'The last gate of heaven',
      enemies: const [
        EnemyConfigs.wisp,
        EnemyConfigs.fallenAngel,
        EnemyConfigs.seraphArcher,
        EnemyConfigs.voidPriest,
        EnemyConfigs.templeGuardian,
      ],
      boss: EnemyConfigs.fallenSeraph,
      weakTo: WeaponElement.holy,
      theme: const MapTheme(
        shades: [
          Color(0xFFE9E2C8),
          Color(0xFFEEE7CF),
          Color(0xFFE3DCC0),
          Color(0xFFF1EBD6)
        ],
        tuft: Color(0xFFCDBF8A),
        stone: Color(0xFFB9AE8A),
        patch: Color(0x1AFFF2A8),
        prop: PropKind.crystal,
        propA: Color(0xFFD9A82A),
        propB: Color(0xFFFFE08A),
        propC: Color(0xFFFFFDF0),
        accent: Color(0xFFFFE08A),
      ),
    ),
  ];

  static final all = <StageDef>[
    for (final c in chapters)
      for (var i = 0; i < StageDef.perChapter; i++) StageDef(c, i),
  ];
}
