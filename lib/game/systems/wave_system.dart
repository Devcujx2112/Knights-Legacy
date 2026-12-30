import 'dart:math' as math;

import 'package:flame/components.dart';

import '../../data/configs/enemy_config.dart';
import '../../data/configs/stage_config.dart';
import '../components/enemies/enemy.dart';
import '../knight_game.dart';
import '../world/arena_world.dart';

/// Runs the waves of one stage: spawns enemies just outside the screen,
/// brings the boss on the last wave of a boss stage, and reports the stage
/// as cleared once the final wave is dead.
class WaveSystem extends Component with HasGameReference<KnightGame> {
  WaveSystem(this.stage);

  final StageDef stage;
  int wave = 0;
  double _intermission = 1.5;
  bool _done = false;
  final math.Random _rng = math.Random();
  final List<EnemyConfig> _queue = [];
  double _spawnTimer = 0;

  bool isBossWave(int w) => stage.isBoss && w == stage.waves;

  @override
  void update(double dt) {
    if (game.player.isDead || _done) return;
    if (_queue.isNotEmpty) {
      _spawnTimer -= dt;
      // Trickle spawns (several per tick) so one frame never allocates a wave.
      var n = 0;
      while (_queue.isNotEmpty && _spawnTimer <= 0 && n < 3) {
        _spawn(_queue.removeLast(), _ringPoint());
        n++;
        _spawnTimer = 0.12;
      }
      return;
    }
    if (game.pool.active.isEmpty) {
      _intermission -= dt;
      if (_intermission > 0) return;
      if (wave >= stage.waves) {
        _done = true;
        game.onStageCleared();
      } else {
        _startNext();
      }
    }
  }

  void _startNext() {
    wave++;
    final roster = stage.roster;
    var count = stage.enemiesInWave(wave);
    if (isBossWave(wave)) count ~/= 2;
    var ranged = 0;
    for (var i = 0; i < count; i++) {
      // First wave is the two weakest types; later waves mix the roster.
      var c = roster[_rng.nextInt(wave == 1 ? 2 : roster.length)];
      // Keep shooters to a quarter of the wave so there is room to move.
      if (c.shot != null && ++ranged > count ~/ 4) c = roster.first;
      _queue.add(c);
    }
    _queue.shuffle(_rng);
    // removeLast() spawns the boss first.
    if (isBossWave(wave)) _queue.add(stage.chapter.boss);
    _intermission = 2.5;
    game.wave.value = wave;
  }

  /// A point just outside the visible area, around the player.
  Vector2 _ringPoint() {
    final pl = game.player.position;
    final v = game.camera.visibleWorldRect;
    final half = math.sqrt(v.width * v.width + v.height * v.height) / 2;
    final a = _rng.nextDouble() * math.pi * 2;
    final r = half + 30 + _rng.nextDouble() * 90;
    return Vector2(pl.x + math.cos(a) * r, pl.y + math.sin(a) * r);
  }

  /// Boss ability: minions appear next to it.
  void summon(Vector2 around, int count, [String? id]) {
    final minion = id == null ? stage.roster.first : EnemyConfigs.byId(id);
    for (var i = 0; i < count; i++) {
      final a = _rng.nextDouble() * math.pi * 2;
      final r = 70 + _rng.nextDouble() * 60;
      _spawn(minion,
          Vector2(around.x + math.cos(a) * r, around.y + math.sin(a) * r));
    }
  }

  /// Smaller enemies left behind by a splitting one.
  void split(Enemy from, String id) {
    for (final side in const [-1.0, 1.0]) {
      _spawn(EnemyConfigs.byId(id),
          Vector2(from.x + side * 18, from.y + _rng.nextDouble() * 10));
    }
  }

  void _spawn(EnemyConfig c, Vector2 at) {
    final b = ArenaWorld.bounds.deflate(40);
    at.x = at.x.clamp(b.left, b.right);
    at.y = at.y.clamp(b.top, b.bottom);
    final Enemy e;
    if (c.boss) {
      e = Enemy();
      game.pool.active.add(e);
      e.spawn(c, at,
          hpScale: 1 + stage.global * 0.2, dmgScale: stage.damageScale);
      game.bossName = c.name;
      game.bossHp.value = 1;
    } else {
      e = game.pool.obtain();
      e.spawn(
        c,
        at,
        hpScale: stage.hpScale * (1 + (wave - 1) * 0.08),
        dmgScale: stage.damageScale,
        spdScale: stage.speedScale,
      );
    }
    game.world.add(e);
  }
}
