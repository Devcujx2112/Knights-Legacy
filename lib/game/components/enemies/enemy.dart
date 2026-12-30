import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/enemy_config.dart';
import '../../knight_game.dart';
import '../../rendering/humanoid_painter.dart';
import '../effects/damage_text.dart';
import 'enemy_shot.dart';
import 'boss_brain.dart';

/// Pooled enemy with chase-and-attack AI. Re-initialised via [spawn].
/// [position] is the point between the feet.
class Enemy extends PositionComponent with HasGameReference<KnightGame> {
  Enemy() : super(anchor: Anchor.center);

  late EnemyConfig config;
  double hp = 1, maxHp = 1, damage = 1, speed = 1;
  double _attackTimer = 0;
  static const double castTime = 0.5;
  double _cast = 0;
  double _hitFlash = 0;
  double _swing = 0;
  double _walk = 0;
  double _facing = 0;
  bool _moving = false;
  bool alive = false;
  final Vector2 _knock = Vector2.zero();
  double _burn = 0, _burnDps = 0, _burnTick = 0, _chill = 0;
  final Paint _status = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;

  /// Fire: damage over time.
  void ignite(double dps, double time) {
    _burnDps = math.max(_burnDps, dps);
    _burn = time;
  }

  /// Ice: halves movement speed.
  void chill(double time, {double factor = 0.45}) {
    _chill = math.max(_chill, time);
    // Bosses can be slowed a little, never frozen.
    _chillFactor = config.boss ? math.max(factor, 0.7) : factor;
  }

  double _chillFactor = 0.45;

  /// Boss skills; null for regular enemies.
  BossBrain? brain;
  final Paint _tele = Paint();

  final HumanoidPainter _painter = HumanoidPainter();
  final Paint _hpBack = Paint()..color = const Color(0xAA000000);
  final Paint _hpFill = Paint()..color = const Color(0xFFE53935);

  double get radius => config.radius;

  void spawn(EnemyConfig c, Vector2 at,
      {double hpScale = 1, double dmgScale = 1, double spdScale = 1}) {
    config = c;
    maxHp = hp = c.maxHp * hpScale;
    damage = c.damage * dmgScale;
    speed = c.speed * spdScale;
    position.setFrom(at);
    _attackTimer = c.attackCooldown * 0.5;
    _hitFlash = 0;
    _swing = 0;
    _cast = 0;
    _walk = 0;
    _knock.setZero();
    _burn = _chill = _burnTick = 0;
    _burnDps = 0;
    _walk = at.x; // de-sync walk cycles
    brain = c.boss ? BossBrain(this) : null;
    alive = true;
  }

  void takeDamage(double amount,
      {bool crit = false, double? fromAngle, Color? color}) {
    if (!alive || (brain?.hidden ?? false)) return;
    // Element counters apply to every kind of damage.
    amount *= game.damageBonus(boss: config.boss);
    hp -= amount;
    _hitFlash = 0.1;
    if (fromAngle != null) {
      final k = (crit ? 260.0 : 160.0) * (config.boss ? 0.1 : 1);
      _knock.setValues(math.cos(fromAngle) * k, math.sin(fromAngle) * k);
    }
    final at = position + Vector2(0, -config.style.height - 4);
    game.world.add(color == null
        ? DamageText(at: at, amount: amount, crit: crit)
        : DamageText.label(
            at: at, text: amount.round().toString(), color: color));
    if (config.boss) game.bossHp.value = (hp / maxHp).clamp(0.0, 1.0);
    if (hp <= 0) {
      alive = false;
      game.onEnemyKilled(this);
    }
  }

  @override
  void update(double dt) {
    if (!alive) return;
    final player = game.player;
    final dx = player.x - x, dy = player.y - y;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (_hitFlash > 0) _hitFlash -= dt;
    if (_swing > 0) _swing = math.max(0, _swing - dt / 0.25);
    _attackTimer -= dt;
    if (_chill > 0) _chill -= dt;
    if (_burn > 0) {
      _burn -= dt;
      _burnTick += dt;
      if (_burnTick >= 0.5) {
        _burnTick = 0;
        takeDamage(_burnDps * 0.5, color: const Color(0xFFFF8A3D));
        if (!alive) return;
      }
    }
    var speed = _chill > 0 ? this.speed * _chillFactor : this.speed;
    final b = brain;
    if (b != null) {
      if (b.enraged) speed *= 1.3;
      if (b.update(dt)) {
        _facing = math.atan2(dy, dx);
        _moving = b.move == BossMove.charge;
        _walk += dt * 6;
        priority = position.y.toInt();
        return;
      }
    }
    _facing = math.atan2(dy, dx);

    // Knockback decays quickly.
    if (_knock.length2 > 1) {
      position.addScaled(_knock, dt);
      _knock.scale(math.max(0, 1 - 10 * dt));
    }

    final reach = radius + player.radius + config.attackRange;
    final shot = config.shot;
    // Shooters back off when the knight gets close.
    final retreat = shot != null && dist < reach * 0.55;
    _moving = dist > reach || retreat;
    if (retreat) {
      if (dist > 0.001) {
        x -= dx / dist * speed * 0.6 * dt;
        y -= dy / dist * speed * 0.6 * dt;
      }
      _walk += dt * (4 + speed / 30);
    } else if (_moving) {
      if (dist > 0.001) {
        x += dx / dist * speed * dt;
        y += dy / dist * speed * dt;
      }
      _walk += dt * (5 + speed / 22);
    } else {
      _walk += dt * 3;
    }
    final inRange = dist <= reach + 6;
    if (shot != null) {
      // Wind up visibly, then release: time to step aside.
      if (_cast > 0) {
        _cast -= dt;
        if (_cast <= 0 && !player.isDead) {
          _swing = 1;
          game.world.add(EnemyShot(
              at: position + Vector2(0, -26),
              target: player.position + Vector2(0, -24),
              kind: shot,
              damage: damage));
        }
      } else if (inRange && _attackTimer <= 0) {
        _attackTimer = config.attackCooldown;
        _cast = castTime;
      }
    } else if (!_moving) {
      if (_attackTimer <= 0 && !player.isDead) {
        _attackTimer = config.attackCooldown;
        _swing = 1;
        player.takeDamage(damage);
      }
    }
    game.separate(this);
    priority = position.y.toInt();
  }

  @override
  void render(Canvas canvas) {
    brain?.render(canvas, _tele);
    if (brain?.hidden ?? false) return;
    if (_chill > 0 || _burn > 0) {
      _status.color =
          _chill > 0 ? const Color(0xCC7FE3FF) : const Color(0xCCFF7A2E);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset.zero,
              width: 38 * config.style.scale,
              height: 14 * config.style.scale),
          _status);
    }
    if (_cast > 0 && config.shot != null) {
      final f = 1 - _cast / castTime;
      _tele
        ..style = PaintingStyle.fill
        ..color = EnemyShot.colorOf(config.shot!).withValues(alpha: 0.45);
      canvas.drawCircle(
          Offset(0, -config.style.height - 6), 2 + f * 6, _tele);
    }
    final right = math.cos(_facing) >= 0;
    final aiming = config.style.held == HeldKind.bow;
    final idle = aiming ? _facing : (right ? -0.9 : -math.pi + 0.9);
    _painter.paint(
      canvas,
      config.style,
      facing: _facing,
      walk: _walk,
      moving: _moving,
      weaponAngle:
          _swing > 0 && !aiming ? _facing + (_swing - 0.5) * 2.2 : idle,
      flash: _hitFlash > 0,
    );
    if (hp < maxHp) {
      final w = 30 * config.style.scale;
      final top = -config.style.height - 12;
      canvas.drawRect(Rect.fromLTWH(-w / 2, top, w, 4), _hpBack);
      canvas.drawRect(
          Rect.fromLTWH(-w / 2, top, w * (hp / maxHp).clamp(0, 1), 4), _hpFill);
    }
  }
}
