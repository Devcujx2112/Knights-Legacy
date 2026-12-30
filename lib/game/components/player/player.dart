import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../data/configs/character_config.dart';
import '../../../data/configs/weapon_config.dart';
import '../../knight_game.dart';
import '../../rendering/humanoid_painter.dart';
import '../../world/arena_world.dart';

/// The knight. Moves from the joystick with acceleration/deceleration and
/// auto-faces its movement direction (or its attack target while swinging).
/// [position] is the point between the feet.
class Player extends PositionComponent with HasGameReference<KnightGame> {
  Player(this.character) : super(anchor: Anchor.center) {
    maxHp = hp = 100 * character.hp;
    baseDamage = 14 * character.damage;
    baseCooldown = 0.55 / character.attackSpeed;
    baseCrit = 0.15 + character.crit;
    maxSpeed = 190 * character.moveSpeed;
  }

  final CharacterDef character;
  HumanoidStyle get style => character.style;

  // Stats (set from the character; permanent upgrades come later).
  double maxHp = 100;
  double hp = 100;
  double baseDamage = 14;
  double baseCooldown = 0.55;
  double baseRange = 85;
  double baseCrit = 0.15;
  double critMultiplier = 2.0;
  double maxSpeed = 190;
  double acceleration = 900;
  double deceleration = 1100;
  WeaponDef weapon = Weapons.ironSword;

  /// Level of the held weapon, 1..[Stars.max].
  int stars = 1;

  double get damage => baseDamage * weapon.damageMult * Stars.mult(stars);
  double get attackCooldown =>
      baseCooldown * weapon.type.cooldownMult * weapon.element.cooldownMult;
  double get attackRange => baseRange * weapon.type.rangeMult;
  double get critChance =>
      baseCrit + weapon.critBonus + weapon.element.critBonus;
  double get radius => 16;
  double facing = math.pi / 2;
  double swing = 0; // 1 -> 0 while the sword swings
  double _aim = 0;
  double _walk = 0;
  double _time = 0;
  double _hurtFlash = 0;
  final Vector2 velocity = Vector2.zero();
  final Vector2 _target = Vector2.zero();
  final HumanoidPainter _painter = HumanoidPainter();

  bool get isDead => hp <= 0;

  double _dashT = 0, _invuln = 0;

  /// Skills can make the knight untouchable for a moment.
  void invulnerable(double seconds) => _invuln = math.max(_invuln, seconds);

  final Vector2 _dashVel = Vector2.zero();

  /// Skill dash: fast straight move, invulnerable while it lasts.
  void dash(double angle, double distance, double time) {
    _dashT = time;
    _dashVel.setValues(
        math.cos(angle) * distance / time, math.sin(angle) * distance / time);
    facing = angle;
  }

  void takeDamage(double amount) {
    if (isDead || _dashT > 0 || _invuln > 0) return;
    hp = math.max(0, hp - amount);
    _hurtFlash = 0.12;
    game.hp.value = hp;
    game.shake(3);
    if (isDead) game.onPlayerDied();
  }

  void heal(double amount) {
    hp = math.min(maxHp, hp + amount);
    game.hp.value = hp;
  }

  void equip(WeaponDef r, {int level = 1}) {
    weapon = r;
    stars = level;
    game.weapon.value = r;
    game.stars.value = level;
  }

  @override
  void update(double dt) {
    if (isDead) return;
    _time += dt;
    if (_invuln > 0) _invuln -= dt;
    if (_hurtFlash > 0) _hurtFlash -= dt;
    if (swing > 0) swing = math.max(0, swing - dt / 0.22);

    final stick = game.joystick.value;
    _target
      ..setFrom(stick)
      ..scale(maxSpeed);
    // Accelerate toward target velocity; decelerate faster when releasing.
    final rate = stick.isZero() ? deceleration : acceleration;
    final dvx = _target.x - velocity.x, dvy = _target.y - velocity.y;
    final dvLen = math.sqrt(dvx * dvx + dvy * dvy);
    final step = rate * dt;
    if (dvLen <= step) {
      velocity.setFrom(_target);
    } else {
      velocity.x += dvx / dvLen * step;
      velocity.y += dvy / dvLen * step;
    }

    if (_dashT > 0) {
      _dashT -= dt;
      position.addScaled(_dashVel, dt);
    } else {
      position.addScaled(velocity, dt);
    }
    final b = ArenaWorld.bounds.deflate(radius + 6);
    position.x = position.x.clamp(b.left, b.right);
    position.y = position.y.clamp(b.top, b.bottom);

    final speed = velocity.length;
    _walk += dt * (speed > 12 ? 5 + speed / 22 : 3);
    if (swing <= 0 && speed > 10) {
      facing = _lerpAngle(facing, math.atan2(velocity.y, velocity.x), 14 * dt);
    }
    priority = position.y.toInt();
  }

  /// Face [angle] immediately and start the sword swing animation.
  void swingToward(double angle) {
    facing = angle;
    _aim = angle;
    swing = 1;
  }

  static double _lerpAngle(double a, double b, double t) {
    var d = (b - a) % (2 * math.pi);
    if (d > math.pi) d -= 2 * math.pi;
    return a + d * t.clamp(0, 1);
  }

  @override
  void render(Canvas canvas) {
    final right = math.cos(facing) >= 0;
    final ranged = weapon.type.ranged;
    // Bows and crossbows point where the knight looks instead of swinging.
    final idle = ranged
        ? (swing > 0 ? _aim : facing)
        : (right ? -1.05 : -math.pi + 1.05);
    _painter.paint(
      canvas,
      style,
      facing: facing,
      walk: _walk,
      moving: velocity.length2 > 144,
      weaponAngle:
          swing > 0 && !ranged ? _aim + (swing - 0.5) * 2.6 : idle,
      flash: _hurtFlash > 0,
      weapon: weapon,
      time: _time,
    );
  }
}
