import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../data/configs/weapon_config.dart';
import '../components/effects/damage_text.dart';
import '../components/effects/hit_burst.dart';
import '../components/enemies/enemy.dart';
import '../components/skills/chain_flash.dart';
import '../components/skills/dash_trail.dart';
import '../components/skills/dragon_spirit.dart';
import '../components/skills/element_strike.dart';
import '../components/skills/fissure.dart';
import '../components/skills/frost_barrage.dart';
import '../components/skills/ice_nova.dart';
import '../components/skills/judgment_hammer.dart';
import '../components/skills/line_slash.dart';
import '../components/skills/meteor_fall.dart';
import '../components/skills/orbit_blades.dart';
import '../components/skills/phoenix.dart';
import '../components/skills/player_arrow.dart';
import '../components/skills/ranged_skills.dart';
import '../components/skills/shock_ring.dart';
import '../components/skills/spin_aura.dart';
import '../components/skills/sword_rain.dart';
import '../components/skills/thunderstorm.dart';
import '../components/skills/wave_projectile.dart';
import '../knight_game.dart';

/// Rage meter + weapon skills. Every enemy hit by a normal attack adds rage;
/// at full rage the player can cast the unique skill of the equipped weapon.
class SkillSystem extends Component with HasGameReference<KnightGame> {
  static const double ragePerHit = 0.06;

  bool get ready => game.rage.value >= 1;

  void addRage(int hits) {
    if (hits <= 0 || ready) return;
    game.rage.value = math.min(1, game.rage.value +
            hits * ragePerHit * game.player.weapon.element.rageMult);
  }

  /// Direction to the nearest enemy, or the knight's facing if none is near.
  double _aim() {
    final p = game.player;
    Enemy? best;
    var bd = 620.0;
    for (final e in game.pool.active) {
      if (!e.alive) continue;
      final d = e.position.distanceTo(p.position);
      if (d < bd) {
        bd = d;
        best = e;
      }
    }
    return best == null ? p.facing : math.atan2(best.y - p.y, best.x - p.x);
  }

  /// Position of the nearest enemy, or a spot ahead of the knight.
  Vector2 _focus() {
    final p = game.player;
    final a = _aim();
    Enemy? best;
    var bd = 320.0;
    for (final e in game.pool.active) {
      final d = e.position.distanceTo(p.position);
      if (e.alive && d < bd) {
        bd = d;
        best = e;
      }
    }
    return best?.position.clone() ??
        p.position + Vector2(math.cos(a) * 140, math.sin(a) * 140);
  }

  void cast() {
    final p = game.player;
    if (!ready || p.isDead || game.paused) return;
    game.rage.value = 0;
    final w = p.weapon;
    final aim = _aim();
    final c = w.fxColor;
    final at = p.position;
    p.swingToward(aim);
    // Cast feedback: freeze-frame, colour flash, skill name.
    game.hitStop(0.09);
    game.flash(c, 0.22 + w.rarity.index * 0.03);
    game.world.add(DamageText.label(
        at: at + Vector2(0, -96),
        text: w.skill.label.toUpperCase(),
        color: c,
        fontSize: 22,
        life: 1.1,
        rise: 22));
    game.world.add(ShockRing(
        at: at, maxRadius: 70, mult: 0, color: c, visualOnly: true));

    switch (w.skill) {
      case WeaponSkill.swordWave:
        game.world.add(WaveProjectile(at: at, angle: aim, color: c));
        game.shake(7);
      case WeaponSkill.bladeStorm:
        game.world.add(SpinAura(color: c));
      case WeaponSkill.piercingDash:
        _line(aim, length: 330, halfWidth: 42, mult: 4, color: c);
        game.world.add(DashTrail(at: at, angle: aim, length: 300, color: c));
        p.dash(aim, 300, 0.18);
        game.shake(8);
      case WeaponSkill.whirlwind:
        game.world
            .add(ShockRing(at: at, maxRadius: 200, mult: 2.5, color: c));
        game.world.add(OrbitBlades(weapon: w));
        game.shake(9);
      case WeaponSkill.worldSplitter:
        _line(aim, length: 380, halfWidth: 58, mult: 5, color: c);
        game.world.add(Fissure(at: at, angle: aim, length: 380, color: c));
        game.shake(16);
      case WeaponSkill.goldenDragon:
        game.world.add(DragonSpirit(at: at, angle: aim, color: c));
        game.shake(10);
      case WeaponSkill.earthquake:
        for (var i = 0; i < 3; i++) {
          game.world.add(ShockRing(
              at: at,
              maxRadius: 170.0 + i * 70,
              mult: 2.6 - i * 0.5,
              color: c,
              stun: 2.5,
              cracks: i == 0,
              delay: i * 0.2));
        }
        game.shake(20);
      case WeaponSkill.glacialPrison:
        game.world.add(IceNova(at: at));
        game.shake(14);
      case WeaponSkill.frostBarrage:
        game.world.add(FrostBarrage(at: at, angle: aim));
        game.shake(6);
      case WeaponSkill.thunderFlash:
        game.world.add(ChainFlash());
      case WeaponSkill.phoenixStrike:
        game.world.add(Phoenix(at: at, angle: aim));
        game.shake(8);
      case WeaponSkill.thunderstorm:
        game.world.add(Thunderstorm());
      case WeaponSkill.meteorFall:
        game.world.add(MeteorFall());
      case WeaponSkill.swordRain:
        game.world.add(SwordRain(at: at));
      case WeaponSkill.heavensJudgment:
        game.world.add(JudgmentHammer(at: at, weapon: w));
      case WeaponSkill.arrowFan:
        for (var i = 0; i < 24; i++) {
          game.world.add(PlayerArrow(
              at: at + Vector2(0, -28),
              angle: aim + i * math.pi / 12,
              damage: p.damage * 2.2,
              crit: true,
              pierce: 3,
              color: c));
        }
        game.shake(8);
      case WeaponSkill.ballista:
        game.world.add(PlayerArrow(
            at: at + Vector2(0, -28),
            angle: aim,
            damage: p.damage * 6,
            crit: true,
            pierce: 999,
            color: c,
            heavy: true,
            scale2: 3.4));
        game.shake(14);
      case WeaponSkill.blizzard:
        game.world.add(Blizzard(at: _focus(), color: c));
      case WeaponSkill.arrowRain:
        game.world.add(ArrowRain(at: _focus(), color: c));
      case WeaponSkill.starBeam:
        game.world.add(StarBeam(start: aim, color: c));
      case WeaponSkill.bombardment:
        game.world.add(Bombardment(color: c));
      case WeaponSkill.flamePillars:
        game.world.add(FlamePillars(at: at, angle2: aim, color: c));
      case WeaponSkill.soulReaper:
        for (var i = 0; i < 3; i++) {
          game.world.add(ReaperBlade(angle2: aim + i * math.pi * 2 / 3, weapon: w));
        }
    }
  }

  /// Instant damage inside a rectangle starting at the knight.
  void _line(double aim,
      {required double length,
      required double halfWidth,
      required double mult,
      required Color color}) {
    final p = game.player;
    final cx = math.cos(aim), sy = math.sin(aim);
    game.world.add(LineSlash(
        at: p.position + Vector2(0, -28),
        angle: aim,
        length: length,
        halfWidth: halfWidth,
        color: color));
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (!e.alive) continue;
      final dx = e.x - p.x, dy = e.y - p.y;
      final along = dx * cx + dy * sy;
      final side = (-dx * sy + dy * cx).abs();
      if (along < -20 || along > length + e.radius) continue;
      if (side > halfWidth + e.radius) continue;
      strike(e, mult, aim);
    }
  }

  /// Damages every enemy within [radius] of a world point (optionally only
  /// outside [inner], for ring-shaped hits). Returns how many were hit.
  int hitArea(double cx, double cy, double radius, double mult,
      {double stun = 0, bool fx = true, double inner = 0}) {
    var hits = 0;
    final list = game.pool.active;
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (!e.alive) continue;
      final dx = e.x - cx, dy = e.y - cy;
      final d2 = dx * dx + dy * dy;
      final r = radius + e.radius;
      if (d2 > r * r || d2 < inner * inner) continue;
      hits++;
      strike(e, mult, math.atan2(dy, dx), stun: stun, fx: fx);
    }
    return hits;
  }

  /// On-hit effect of the held weapon after [dmg] landed on [e].
  void onWeaponHit(Enemy e, double dmg) {
    final p = game.player;
    final w = p.weapon;
    if (w.element == WeaponElement.holy) p.heal(1.5);
    if (!e.alive) return;
    if (w.element == WeaponElement.fire) {
      e.ignite(dmg * 0.3, 2.0);
      game.spreadFire(e, dmg * 0.15, 2.0);
    } else if (w.element == WeaponElement.ice) {
      e.chill(1.8);
    }
  }

  /// Applies skill damage plus the weapon's elemental on-hit effect.
  void strike(Enemy e, double mult, double angle,
      {double stun = 0, bool fx = true}) {
    final p = game.player;
    final w = p.weapon;
    final dmg = p.damage * mult;
    game.world.add(HitBurst(
        at: e.position + Vector2(0, -e.config.style.height * 0.5),
        color: w.fxColor,
        big: true));
    if (fx) {
      game.world.add(ElementStrike(
          at: e.position,
          element: w.element,
          color: w.fxColor,
          lightning: w.lightning));
    }
    e.takeDamage(dmg, crit: true, fromAngle: angle);
    if (!e.alive) return;
    if (stun > 0) e.chill(stun, factor: 0.05);
    switch (w.element) {
      case WeaponElement.fire:
        e.ignite(dmg * 0.25, 3.0);
        game.spreadFire(e, dmg * 0.12, 2.0);
      case WeaponElement.ice:
        e.chill(3.0);
      case WeaponElement.holy:
        p.heal(1.5);
      case WeaponElement.iron:
        break;
    }
  }
}
