import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/enemy_config.dart';
import '../../world/arena_world.dart';
import '../effects/damage_text.dart';
import '../skills/shock_ring.dart';
import 'enemy.dart';
import 'enemy_shot.dart';
import 'hazards.dart';

/// Runs a boss's skills in turn. Below half health the boss is enraged:
/// shorter pauses and denser attacks.
class BossBrain {
  BossBrain(this.boss);

  final Enemy boss;
  final math.Random _rng = math.Random();
  int _next = 0;
  double _cooldown = 2.5, _t = 0, _tick = 0, _angle = 0;
  int _step = 0;
  BossMove? move;

  /// Underground or in the shadows: cannot be seen or hurt.
  bool hidden = false;

  final Vector2 _dir = Vector2.zero();
  final Vector2 _mark = Vector2.zero();
  bool _struck = false;

  bool get enraged => boss.hp < boss.maxHp * 0.5;

  Color get color => boss.config.style.trim;

  ShotKind get _shot => switch (boss.config.id) {
        'dark_lord' => ShotKind.shadow,
        'scorpion_king' => ShotKind.sand,
        'demon_lord' => ShotKind.fire,
        'fallen_seraph' => ShotKind.light,
        'frost_giant' => ShotKind.ice,
        _ => ShotKind.venom,
      };

  HazardLook get _look => switch (boss.config.id) {
        'demon_lord' => HazardLook.meteor,
        'frost_giant' => HazardLook.ice,
        'fallen_seraph' => HazardLook.light,
        'scorpion_king' => HazardLook.sand,
        _ => HazardLook.rock,
      };

  /// Returns true while a skill controls the boss (no normal chasing).
  bool update(double dt) {
    final game = boss.game;
    final player = game.player;
    if (move == null) {
      _cooldown -= dt;
      if (_cooldown > 0 || player.isDead) return false;
      if (boss.position.distanceTo(player.position) > 520) return false;
      _start(boss.config.moves[_next++ % boss.config.moves.length]);
      return true;
    }
    _t += dt;
    _tick -= dt;
    switch (move!) {
      case BossMove.slam:
        if (_t >= 1.0) {
          _burst(boss.position, 170, 1.8);
          _end();
        }
      case BossMove.charge:
        if (_t < 0.85) break;
        if (_t < 1.25) {
          boss.position.addScaled(_dir, 950 * dt);
          _clamp(boss.position);
          if (!_struck &&
              boss.position.distanceTo(player.position) <
                  boss.radius + player.radius + 10) {
            _struck = true;
            player.takeDamage(boss.damage * 1.6);
            game.shake(14);
          }
        } else {
          _end();
        }
      case BossMove.ring:
        final waves = enraged ? 3 : 2;
        if (_t > 0.6 && _step < waves && _tick <= 0) {
          _tick = 0.45;
          for (var i = 0; i < 16; i++) {
            _fire(i * math.pi / 8 + _step * math.pi / 16);
          }
          _step++;
        }
        if (_t > 0.8 + waves * 0.45) _end();
      case BossMove.spiral:
        if (_t > 0.5 && _tick <= 0) {
          _tick = enraged ? 0.07 : 0.11;
          _angle += 0.33;
          _fire(_angle);
          _fire(_angle + math.pi);
          if (enraged) _fire(_angle + math.pi / 2);
        }
        if (_t > 2.8) _end();
      case BossMove.fan:
        if (_t > 0.5 && _step < 3 && _tick <= 0) {
          _tick = 0.4;
          _step++;
          final aim = math.atan2(player.y - boss.y, player.x - boss.x);
          final n = enraged ? 4 : 3;
          for (var i = -n; i <= n; i++) {
            _fire(aim + i * 0.2);
          }
        }
        if (_t > 1.9) _end();
      case BossMove.blink:
        hidden = _t > 0.25 && _t < 1.05;
        if (_t >= 1.05) {
          boss.position.setFrom(_mark);
          _burst(boss.position, 100, 1.7);
          _end();
        }
      case BossMove.burrow:
        hidden = _t > 0.2 && _t < 1.6;
        // The mound follows the knight, then commits.
        if (_t < 1.15) _mark.setFrom(player.position);
        if (hidden) {
          boss.position.moveToTarget(_mark, 420 * dt);
        }
        if (_t >= 1.6) {
          boss.position.setFrom(_mark);
          _burst(boss.position, 120, 1.8);
          _end();
        }
      case BossMove.rain:
        final count = enraged ? 10 : 7;
        if (_step < count && _tick <= 0) {
          _tick = 0.22;
          // Every other one lands right on the knight.
          final spread = _step.isEven ? 0.0 : 150.0;
          game.world.add(HazardCircle(
              at: player.position +
                  Vector2((_rng.nextDouble() - 0.5) * spread * 2,
                      (_rng.nextDouble() - 0.5) * spread * 2),
              radius: 56,
              warn: 0.9,
              damage: boss.damage * 1.2,
              color: color,
              look: _look));
          _step++;
        }
        if (_t > count * 0.22 + 0.6) _end();
      case BossMove.lines:
        if (_t > 1.3) _end();
      case BossMove.beams:
        if (_t > HazardBeams.life) _end();
      case BossMove.summon:
        if (_t > 0.8) _end();
    }
    return true;
  }

  void _start(BossMove m) {
    final game = boss.game;
    final player = game.player;
    move = m;
    _t = _tick = 0;
    _step = 0;
    _struck = false;
    _dir
      ..setFrom(player.position - boss.position)
      ..normalize();
    _mark.setFrom(player.position);
    game.world.add(DamageText.label(
        at: boss.position + Vector2(0, -boss.config.style.height - 18),
        text: m.label.toUpperCase(),
        color: color,
        fontSize: 18,
        life: 1.0,
        rise: 16));
    switch (m) {
      case BossMove.lines:
        final aim = math.atan2(_dir.y, _dir.x);
        final n = enraged ? 2 : 1;
        for (var i = -n; i <= n; i++) {
          game.world.add(HazardLine(
              at: boss.position,
              angle2: aim + i * 0.42,
              length: 380,
              width2: 46,
              warn: 0.85,
              damage: boss.damage * 1.4,
              color: color));
        }
      case BossMove.charge:
        game.world.add(HazardLine(
            at: boss.position,
            angle2: math.atan2(_dir.y, _dir.x),
            length: 380,
            width2: boss.radius * 2,
            warn: 0.85,
            damage: 0,
            color: color,
            spikes: false));
      case BossMove.beams:
        game.world.add(HazardBeams(
            at: boss.position,
            damage: boss.damage,
            color: color,
            start: _rng.nextDouble() * math.pi,
            spin: (_rng.nextBool() ? 1 : -1) * (enraged ? 0.95 : 0.65)));
      case BossMove.summon:
        if (game.pool.active.length < 14) {
          game.waves.summon(boss.position, enraged ? 4 : 3, boss.config.minion);
        }
      case _:
        break;
    }
  }

  void _end() {
    move = null;
    hidden = false;
    _cooldown = enraged ? 1.6 : 2.8;
  }

  void _fire(double a) {
    final at = boss.position + Vector2(0, -30);
    boss.game.world.add(EnemyShot(
        at: at,
        target: at + Vector2(math.cos(a), math.sin(a)),
        kind: _shot,
        damage: boss.damage * 0.6));
  }

  void _burst(Vector2 at, double radius, double mult) {
    final game = boss.game;
    final p = game.player;
    game.world.add(ShockRing(
        at: at,
        maxRadius: radius,
        mult: 0,
        color: color,
        cracks: true,
        visualOnly: true));
    game.shake(18);
    if (!p.isDead && p.position.distanceTo(at) <= radius + p.radius) {
      p.takeDamage(boss.damage * mult);
    }
  }

  void _clamp(Vector2 v) {
    final b = ArenaWorld.bounds.deflate(40);
    v.x = v.x.clamp(b.left, b.right);
    v.y = v.y.clamp(b.top, b.bottom);
  }

  /// Ground warnings, drawn in the boss's local space.
  void render(Canvas canvas, Paint p) {
    final m = move;
    if (m == null) return;
    void circle(Offset o, double r, double f) {
      p
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: 0.18);
      canvas.drawCircle(o, r, p);
      p.color = color.withValues(alpha: 0.32);
      canvas.drawCircle(o, r * f.clamp(0.0, 1.0), p);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color;
      canvas.drawCircle(o, r, p);
      p.style = PaintingStyle.fill;
    }

    final rel = Offset(_mark.x - boss.x, _mark.y - boss.y);
    if (m == BossMove.slam) circle(Offset.zero, 170, _t);
    if (m == BossMove.blink) circle(rel, 100, _t / 1.05);
    if (m == BossMove.burrow) {
      circle(rel, 120, _t / 1.6);
      if (hidden) {
        p.color = const Color(0xCC6B4A26);
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 70, height: 28), p);
      }
    }
  }
}
