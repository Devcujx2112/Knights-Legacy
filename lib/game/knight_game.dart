import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/experimental.dart' show Rectangle;
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../data/configs/character_config.dart';
import '../data/configs/stage_config.dart';
import '../data/configs/weapon_config.dart';
import 'components/effects/death_puff.dart';
import 'components/effects/screen_fx.dart';
import 'components/enemies/enemy.dart';
import 'components/player/player.dart';
import 'input/dynamic_joystick.dart';
import 'managers/enemy_pool.dart';
import 'systems/combat_system.dart';
import 'systems/loot_system.dart';
import 'systems/skill_system.dart';
import 'systems/wave_system.dart';
import 'world/arena_world.dart';

/// Root Flame game. Gameplay state is exposed through [ValueNotifier]s so the
/// Flutter HUD overlay rebuilds only when values change (no setState per frame).
class KnightGame extends FlameGame<ArenaWorld> {
  KnightGame({
    required this.stage,
    this.character = Heroes.knight,
  }) : super(world: ArenaWorld(stage.chapter.theme));

  final StageDef stage;
  final CharacterDef character;

  /// Called when every wave of the stage is dead.
  void Function()? onCleared;
  bool cleared = false;

  /// Level of the held weapon.
  final ValueNotifier<int> stars = ValueNotifier(1);

  /// Weapon on the ground the player can swap to right now.

  /// True when [element] counters this stage's realm.
  bool isCounter(WeaponElement element) => stage.chapter.weakTo == element;

  /// Damage multiplier of the held weapon against an enemy.
  double damageBonus({required bool boss}) {
    final element = player.weapon.element;
    if (isCounter(element)) return counterMult;
    if (boss && element == WeaponElement.iron) return counterMult;
    return 1;
  }

  /// Fire jumps to enemies standing next to a burning one.
  void spreadFire(Enemy from, double dps, double time) {
    for (final e in pool.active) {
      if (identical(e, from) || !e.alive) continue;
      if (e.position.distanceToSquared(from.position) < 70 * 70) {
        e.ignite(dps, time);
      }
    }
  }

  /// Boss health 0..1, or -1 while no boss is alive.
  final ValueNotifier<double> bossHp = ValueNotifier(-1);
  String bossName = '';

  /// Called once when the run ends (death or quit) with the gold earned.
  void Function(int gold)? onBank;
  bool _banked = false;

  void bank() {
    if (_banked) return;
    _banked = true;
    onBank?.call(gold.value);
  }

  static const overlayHud = 'hud';
  static const overlayPause = 'pause';
  static const overlayGameOver = 'gameOver';
  static const overlayVictory = 'victory';

  late final Player player;
  late final DynamicJoystick joystick;
  late final WaveSystem waves;
  late final LootSystem loot;
  late final SkillSystem skills;
  final ScreenFx screenFx = ScreenFx();
  double _hitStop = 0;
  final EnemyPool pool = EnemyPool();

  final ValueNotifier<double> hp = ValueNotifier(100);
  final ValueNotifier<int> wave = ValueNotifier(0);
  final ValueNotifier<int> kills = ValueNotifier(0);
  final ValueNotifier<int> gold = ValueNotifier(0);

  /// Rage 0..1; full rage unlocks the weapon skill.
  final ValueNotifier<double> rage = ValueNotifier(0);
  final ValueNotifier<WeaponDef> weapon = ValueNotifier(Weapons.ironSword);

  double elapsed = 0;
  double _shake = 0;
  bool isOver = false;
  final math.Random _rng = math.Random();

  @override
  Color backgroundColor() => const Color(0xFF0B0A12);

  @override
  Future<void> onLoad() async {
    player = Player(character)..position = Vector2.all(ArenaWorld.size / 2);
    await world.add(player);
    joystick = DynamicJoystick();
    await camera.viewport.addAll([screenFx, joystick]);
    await world.addAll([
      CombatSystem(),
      waves = WaveSystem(stage),
      loot = LootSystem(),
      skills = SkillSystem(),
    ]);

    camera.viewfinder.zoom = 1.15;
    camera.follow(player, maxSpeed: 1200, snap: false);
    camera.setBounds(
      Rectangle.fromLTRB(0, 0, ArenaWorld.size, ArenaWorld.size),
      considerViewport: true,
    );
    hp.value = player.maxHp;
    overlays.add(overlayHud);
  }

  @override
  void update(double dt) {
    // Hit-stop: briefly slow the whole simulation for impact.
    if (_hitStop > 0) {
      _hitStop -= dt;
      dt *= 0.12;
    }
    super.update(dt);
    if (isOver) return;
    elapsed += dt;
    if (_shake > 0) {
      _shake = math.max(0, _shake - 40 * dt);
      camera.viewfinder.position += Vector2(
        (_rng.nextDouble() - 0.5) * _shake,
        (_rng.nextDouble() - 0.5) * _shake,
      );
    }
  }

  void shake(double amount) => _shake = math.max(_shake, amount);

  void hitStop(double seconds) => _hitStop = math.max(_hitStop, seconds);

  void flash(Color color, double strength) => screenFx.flash(color, strength);

  /// Soft push-apart so enemies do not stack on one pixel.
  void separate(Enemy a) {
    for (final b in pool.active) {
      if (identical(a, b) || !b.alive) continue;
      final dx = a.x - b.x, dy = a.y - b.y;
      final min = a.radius + b.radius;
      final d2 = dx * dx + dy * dy;
      if (d2 > 0 && d2 < min * min) {
        final d = math.sqrt(d2);
        final push = (min - d) * 0.5;
        a.position.add(Vector2(dx / d * push, dy / d * push));
      }
    }
  }

  void onEnemyKilled(Enemy e) {
    kills.value++;
    loot.dropFrom(e);
    world.add(DeathPuff(
        at: e.position, color: e.config.style.skin, scale2: e.config.style.scale));
    final split = e.config.splitInto;
    pool.release(e);
    e.removeFromParent();
    if (split != null) waves.split(e, split);
    if (e.config.boss) {
      bossHp.value = -1;
      shake(26);
      hitStop(0.35);
      flash(e.config.style.trim, 0.6);
    }
  }

  void onPlayerDied() {
    isOver = true;
    bank();
    overlays
      ..remove(overlayHud)
      ..add(overlayGameOver);
    pauseEngine();
  }

  void onStageCleared() {
    if (isOver) return;
    isOver = true;
    cleared = true;
    gold.value += stage.reward;
    onCleared?.call();
    bank();
    overlays
      ..remove(overlayHud)
      ..add(overlayVictory);
    pauseEngine();
  }

  void pauseGame() {
    if (isOver) return;
    pauseEngine();
    overlays.add(overlayPause);
  }

  void resumeGame() {
    overlays.remove(overlayPause);
    resumeEngine();
  }
}
