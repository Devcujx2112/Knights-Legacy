import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/configs/character_config.dart';
import '../../data/configs/weapon_config.dart';
import '../../game/knight_game.dart';
import '../../game/rendering/humanoid_painter.dart';
import '../../game/rendering/weapon_painter.dart';
import '../../shared/theme/app_theme.dart';

const _rageColor = Color(0xFFB667FF);
const _ink = Color(0xFF17111F);

/// In-game HUD. Status lives at the top; every button sits in the bottom
/// right corner so one thumb reaches it and the arena stays clear.
class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.game});
  final KnightGame game;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        child: Stack(
          children: [
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Vitals(game: game),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _PauseButton(onTap: game.pauseGame),
                        const SizedBox(height: 6),
                        _Counter(
                            icon: Icons.monetization_on,
                            color: AppTheme.gold,
                            value: game.gold),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                _StageStrip(game: game),
                const SizedBox(height: 6),
                _BossBar(game: game),
              ],
            ),
            Align(
              alignment: const Alignment(0, -0.45),
              child: _WaveBanner(
                  wave: game.wave,
                  label: (w) => game.waves.isBossWave(w)
                      ? game.stage.chapter.boss.name.toUpperCase()
                      : 'WAVE $w / ${game.stage.waves}'),
            ),
            Positioned(
              right: 0,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Arsenal(game: game),
                  const SizedBox(height: 14),
                  _SkillButton(game: game),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hero portrait with health and rage.
class _Vitals extends StatelessWidget {
  const _Vitals({required this.game});
  final KnightGame game;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              game.character.accent.withValues(alpha: 0.7),
              const Color(0xFF17112A),
            ]),
            border: Border.all(color: AppTheme.gold, width: 2.5),
            boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 6)],
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(painter: _Portrait(game.character)),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            ValueListenableBuilder<double>(
              valueListenable: game.hp,
              builder: (_, hp, _) => SizedBox(
                width: 170,
                height: 19,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _GaugeBar(
                      value: hp / game.player.maxHp,
                      colors: hp / game.player.maxHp < 0.3
                          ? const [Color(0xFFFFB03A), Color(0xFFD9481C)]
                          : const [Color(0xFFFF6B74), Color(0xFFC0152F)],
                      segments: 5,
                    ),
                    Center(
                      child: Text('${hp.ceil()}',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(color: _ink, blurRadius: 2),
                                Shadow(color: _ink, blurRadius: 4),
                              ])),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            ValueListenableBuilder<double>(
              valueListenable: game.rage,
              builder: (_, rage, _) => SizedBox(
                width: 134,
                height: 9,
                child: _GaugeBar(
                  value: rage,
                  colors: rage >= 1
                      ? const [Color(0xFFFFF0A8), Color(0xFFFF9D1E)]
                      : const [Color(0xFFD9A8FF), Color(0xFF7A35D0)],
                  segments: 1,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Portrait extends CustomPainter {
  _Portrait(this.character);
  final CharacterDef character;

  @override
  void paint(Canvas canvas, Size size) {
    // Head and shoulders of the hero.
    canvas.translate(size.width / 2, size.height * 1.45);
    canvas.scale(size.width / 44);
    HumanoidPainter().paint(canvas, character.style,
        facing: math.pi / 2,
        walk: 0,
        moving: false,
        weaponAngle: 1.9);
  }

  @override
  bool shouldRepaint(_Portrait old) => old.character != character;
}

/// Slanted gauge with a pale "damage taken" trail behind the fill.
class _GaugeBar extends StatelessWidget {
  const _GaugeBar(
      {required this.value, required this.colors, required this.segments});
  final double value;
  final List<Color> colors;
  final int segments;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: v),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeInQuart,
      builder: (_, trail, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: v),
        duration: const Duration(milliseconds: 140),
        builder: (_, fill, _) => CustomPaint(
          painter: _GaugePainter(fill, trail, colors, segments),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.fill, this.trail, this.colors, this.segments);
  final double fill;
  final double trail;
  final List<Color> colors;
  final int segments;

  Path _slant(double w, double h) {
    final k = h * 0.55;
    return Path()
      ..moveTo(k, 0)
      ..lineTo(w, 0)
      ..lineTo(w - k, h)
      ..lineTo(0, h)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final frame = _slant(w, h);
    canvas.drawPath(frame, Paint()..color = const Color(0xE60E0A16));
    canvas.save();
    canvas.clipPath(frame);
    if (trail > fill) {
      canvas.drawRect(Rect.fromLTWH(0, 0, w * trail, h),
          Paint()..color = const Color(0xCCFFE9C2));
    }
    final rect = Rect.fromLTWH(0, 0, w * fill, h);
    canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors)
              .createShader(Rect.fromLTWH(0, 0, w, h)));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.14, w * fill, h * 0.22),
        Paint()..color = const Color(0x44FFFFFF));
    final notch = Paint()
      ..color = const Color(0x88000000)
      ..strokeWidth = 1.5;
    for (var i = 1; i < segments; i++) {
      final x = w * i / segments;
      canvas.drawLine(Offset(x + h * 0.3, 0), Offset(x - h * 0.3, h), notch);
    }
    canvas.restore();
    canvas.drawPath(
        frame,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = _ink);
    canvas.drawPath(
        frame,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = AppTheme.gold);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fill != fill || old.trail != trail || old.colors != colors;
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xB3140F22),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppTheme.gold, width: 1.3),
        ),
        child: const Icon(Icons.pause_rounded, color: AppTheme.gold, size: 22),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter(
      {required this.icon, required this.color, required this.value});
  final IconData icon;
  final Color color;
  final ValueNotifier<int> value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        ValueListenableBuilder<int>(
          valueListenable: value,
          builder: (_, v, _) => Text('$v',
              style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(color: _ink, blurRadius: 3),
                    Shadow(color: _ink, blurRadius: 6),
                  ])),
        ),
      ],
    );
  }
}

/// Stage label, one pip per wave, and the kill count.
class _StageStrip extends StatelessWidget {
  const _StageStrip({required this.game});
  final KnightGame game;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(game.stage.label,
            style: const TextStyle(
                color: AppTheme.gold,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(color: _ink, blurRadius: 4)])),
        const SizedBox(width: 8),
        ValueListenableBuilder<int>(
          valueListenable: game.wave,
          builder: (_, wave, _) => Row(
            children: [
              for (var i = 1; i <= game.stage.waves; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: i == wave ? 10 : 7.5,
                      height: i == wave ? 10 : 7.5,
                      decoration: BoxDecoration(
                        color: i < wave
                            ? AppTheme.gold
                            : i == wave
                                ? Colors.white
                                : const Color(0x88140F22),
                        border: Border.all(
                            color: game.stage.isBoss && i == game.stage.waves
                                ? const Color(0xFFFF4D3A)
                                : AppTheme.gold,
                            width: 1.3),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _Counter(
            icon: Icons.whatshot,
            color: const Color(0xFFFF8A65),
            value: game.kills),
      ],
    );
  }
}

/// The weapon in hand.
class _Arsenal extends StatefulWidget {
  const _Arsenal({required this.game});
  final KnightGame game;

  @override
  State<_Arsenal> createState() => _ArsenalState();
}

class _ArsenalState extends State<_Arsenal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
      vsync: this, duration: const Duration(seconds: 3600))
    ..forward();

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return ListenableBuilder(
      listenable: Listenable.merge([game.weapon, game.stars]),
      builder: (_, _) {
        final w = game.weapon.value;
        return _Medal(
          weapon: w,
          stars: game.stars.value,
          counter: game.isCounter(w.element),
          clock: _clock,
        );
      },
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal({
    required this.weapon,
    required this.stars,
    required this.counter,
    required this.clock,
  });
  final WeaponDef weapon;
  final int stars;
  final bool counter;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final c = weapon.element == WeaponElement.iron
        ? weapon.rarity.color
        : weapon.element.color;
    return SizedBox(
      width: 66,
      height: 66,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                c.withValues(alpha: 0.3),
                const Color(0xEB140F22),
              ]),
              border: Border.all(color: c, width: 1.6),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 5)],
            ),
            clipBehavior: Clip.antiAlias,
            child: CustomPaint(painter: _WeaponIcon(weapon, clock)),
          ),
          Positioned(
            bottom: -3,
            child: Text(Stars.text(stars),
                style: const TextStyle(
                    color: AppTheme.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: _ink, blurRadius: 2),
                      Shadow(color: _ink, blurRadius: 4),
                    ])),
          ),
          if (counter)
            const Positioned(
              right: 0,
              top: 0,
              child: CircleAvatar(
                radius: 9,
                backgroundColor: Color(0xFF1F8A45),
                child: Icon(Icons.keyboard_double_arrow_up_rounded,
                    size: 14, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeaponIcon extends CustomPainter {
  _WeaponIcon(this.w, this.clock) : super(repaint: clock);
  final WeaponDef w;
  final Animation<double> clock;
  static final WeaponPainter _painter = WeaponPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.75);
    canvas.scale(size.width / (w.type.length + 22));
    canvas.translate(-w.type.length / 2 + 3, 0);
    _painter.paint(canvas, w, clock.value * 3600);
  }

  @override
  bool shouldRepaint(_WeaponIcon old) => old.w != w;
}

/// Big "WAVE N" title that sweeps in whenever a new wave starts.
class _WaveBanner extends StatefulWidget {
  const _WaveBanner({required this.wave, required this.label});
  final ValueNotifier<int> wave;
  final String Function(int wave) label;

  @override
  State<_WaveBanner> createState() => _WaveBannerState();
}

class _WaveBannerState extends State<_WaveBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void initState() {
    super.initState();
    widget.wave.addListener(_show);
  }

  void _show() => _c.forward(from: 0);

  @override
  void dispose() {
    widget.wave.removeListener(_show);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = _c.value;
          if (t == 0 || t == 1) return const SizedBox.shrink();
          final a = t < 0.15 ? t / 0.15 : (t > 0.75 ? (1 - t) / 0.25 : 1.0);
          final scale = t < 0.15 ? 1.6 - 0.6 * (t / 0.15) : 1.0;
          return Opacity(
            opacity: a.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.label(widget.wave.value),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 38,
                          letterSpacing: 4,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.gold,
                          shadows: [
                            Shadow(color: Color(0xFFFF8A00), blurRadius: 24),
                            Shadow(color: Colors.black, blurRadius: 6),
                          ])),
                  Container(
                    width: 220,
                    height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Color(0x00FFC94D),
                        AppTheme.gold,
                        Color(0x00FFC94D)
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Round skill button: fills with rage, pulses and becomes tappable when full.
class _SkillButton extends StatefulWidget {
  const _SkillButton({required this.game});
  final KnightGame game;

  @override
  State<_SkillButton> createState() => _SkillButtonState();
}

class _SkillButtonState extends State<_SkillButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));

  void _sync() {
    final ready = widget.game.rage.value >= 1;
    if (ready && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!ready && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void initState() {
    super.initState();
    widget.game.rage.addListener(_sync);
  }

  @override
  void dispose() {
    widget.game.rage.removeListener(_sync);
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return ValueListenableBuilder<WeaponDef>(
      valueListenable: game.weapon,
      builder: (_, w, _) => ValueListenableBuilder<double>(
        valueListenable: game.rage,
        builder: (_, rage, _) {
          final ready = rage >= 1;
          final c = w.fxColor;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: ready ? (_) => game.skills.cast() : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, child) => Transform.scale(
                    scale: ready ? 1.08 + 0.08 * _pulse.value : 1.0,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          ready
                              ? c.withValues(alpha: 0.55)
                              : const Color(0xFF2A2140),
                          const Color(0xF20E0A16),
                        ]),
                        border: Border.all(
                            color: ready ? c : Colors.white24, width: 2),
                        boxShadow: ready
                            ? [
                                BoxShadow(
                                    color: c.withValues(
                                        alpha: 0.6 + 0.4 * _pulse.value),
                                    blurRadius: 18 + 16 * _pulse.value,
                                    spreadRadius: 2 + 4 * _pulse.value)
                              ]
                            : const [
                                BoxShadow(color: Colors.black54, blurRadius: 6)
                              ],
                      ),
                      child: child,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 68,
                        height: 68,
                        child: CircularProgressIndicator(
                          value: rage.clamp(0, 1),
                          strokeWidth: 5,
                          strokeCap: StrokeCap.round,
                          color: ready ? Colors.white : _rageColor,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                      Icon(Icons.flash_on_rounded,
                          size: 38, color: ready ? Colors.white : Colors.white38),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  w.skill.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w900,
                    color: ready ? c : Colors.white60,
                    shadows: const [Shadow(blurRadius: 4)],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Boss name and health across the top, shown only while a boss is alive.
class _BossBar extends StatelessWidget {
  const _BossBar({required this.game});
  final KnightGame game;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ValueListenableBuilder<double>(
        valueListenable: game.bossHp,
        builder: (_, v, _) {
          if (v < 0) return const SizedBox.shrink();
          final enraged = v < 0.5;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    '${game.bossName.toUpperCase()}'
                    '${enraged ? '  ·  ENRAGED' : ''}',
                    style: TextStyle(
                        color: enraged
                            ? const Color(0xFFFF6B4A)
                            : const Color(0xFFFFE9C2),
                        fontSize: 13,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w900,
                        shadows: const [
                          Shadow(color: _ink, blurRadius: 3),
                          Shadow(color: Color(0xFFB3121F), blurRadius: 12),
                        ])),
                const SizedBox(height: 3),
                SizedBox(
                  height: 13,
                  width: double.infinity,
                  child: _GaugeBar(
                    value: v,
                    colors: enraged
                        ? const [Color(0xFFFF8A3A), Color(0xFFB3121F)]
                        : const [Color(0xFFE5334B), Color(0xFF6E0B1C)],
                    segments: 2,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
