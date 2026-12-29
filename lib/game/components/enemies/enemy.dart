import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/enemy_config.dart';
import '../../knight_game.dart';
import '../../rendering/humanoid_painter.dart';
import '../effects/damage_text.dart';
import '../skills/shock_ring.dart';

/// Pooled enemy with chase-and-attack AI. Re-initialised via [spawn].
/// [position] is the point between the feet.
class Enemy extends PositionComponent with HasGameReference<KnightGame> {
  Enemy() : super(anchor: Anchor.center);

  late EnemyConfig config;
  double hp = 1, maxHp = 1, damage = 1, speed = 1;
  double _attackTimer = 0;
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

  // Boss only: telegraphed ground slam and minion summons.
  static const double slamRadius = 170;
  static const double slamWindup = 1.0;
  double _slamCd = 4, _windup = 0, _summonCd = 6;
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
    _knock.setZero();
    _burn = _chill = _burnTick = 0;
    _burnDps = 0;
    _walk = at.x; // de-sync walk cycles
    _slamCd = 4;
    _windup = 0;
    _summonCd = 6;
    alive = true;
  }

  void takeDamage(double amount,
      {bool crit = false, double? fromAngle, Color? color}) {
    if (!alive) return;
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
    if (config.boss) {
      final enraged = hp < maxHp * 0.5;
      if (_windup > 0) {
        // Standing still while the slam charges; the red circle warns.
        _windup -= dt;
        _moving = false;
        if (_windup <= 0) _slam();
        priority = position.y.toInt();
        return;
      }
      _slamCd -= dt;
      if (_slamCd <= 0 && dist < 260) {
        _windup = slamWindup;
        _slamCd = enraged ? 3.5 : 5.5;
        _swing = 1;
      }
      if (enraged) {
        speed *= 1.35;
        _summonCd -= dt;
        if (_summonCd <= 0) {
          _summonCd = 9;
          game.waves.summon(position, 3);
        }
      }
    }
    _facing = math.atan2(dy, dx);

    // Knockback decays quickly.
    if (_knock.length2 > 1) {
      position.addScaled(_knock, dt);
      _knock.scale(math.max(0, 1 - 10 * dt));
    }

    final reach = radius + player.radius + config.attackRange;
    _moving = dist > reach;
    if (_moving) {
      if (dist > 0.001) {
        x += dx / dist * speed * dt;
        y += dy / dist * speed * dt;
      }
      _walk += dt * (5 + speed / 22);
    } else {
      _walk += dt * 3;
      if (_attackTimer <= 0 && !player.isDead) {
        _attackTimer = config.attackCooldown;
        _swing = 1;
        player.takeDamage(damage);
      }
    }
    game.separate(this);
    priority = position.y.toInt();
  }

  void _slam() {
    final p = game.player;
    game.world.add(ShockRing(
        at: position,
        maxRadius: slamRadius,
        mult: 0,
        color: config.style.trim,
        cracks: true,
        visualOnly: true));
    game.shake(18);
    if (!p.isDead &&
        p.position.distanceTo(position) <= slamRadius + p.radius) {
      p.takeDamage(damage * 1.8);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_windup > 0) {
      final f = 1 - _windup / slamWindup;
      _tele
        ..style = PaintingStyle.fill
        ..color = const Color(0x33FF2A2A);
      canvas.drawCircle(Offset.zero, slamRadius, _tele);
      _tele.color = const Color(0x55FF3B30);
      canvas.drawCircle(Offset.zero, slamRadius * f, _tele);
      _tele
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xDDFF5A4A);
      canvas.drawCircle(Offset.zero, slamRadius, _tele);
    }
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
    final right = math.cos(_facing) >= 0;
    final idle = right ? -0.9 : -math.pi + 0.9;
    _painter.paint(
      canvas,
      config.style,
      facing: _facing,
      walk: _walk,
      moving: _moving,
      weaponAngle: _swing > 0 ? _facing + (_swing - 0.5) * 2.2 : idle,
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
