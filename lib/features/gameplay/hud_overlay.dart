import 'package:flutter/material.dart';

import '../../data/configs/weapon_config.dart';
import '../../game/knight_game.dart';
import '../../game/rendering/weapon_painter.dart';
import '../../shared/theme/app_theme.dart';

const _rageColor = Color(0xFFB667FF);
const _rageFull = Color(0xFFFFB02E);

class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.game});
  final KnightGame game;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          ValueListenableBuilder<double>(
                            valueListenable: game.hp,
                            builder: (_, hp, _) => _Bar(
                              value: hp / game.player.maxHp,
                              height: 24,
                              icon: Icons.favorite,
                              colors: const [
                                Color(0xFFFF6B6B),
                                Color(0xFFD42B3A),
                                Color(0xFF8E1220)
                              ],
                              label:
                                  '${hp.ceil()} / ${game.player.maxHp.ceil()}',
                            ),
                          ),
                          const SizedBox(height: 5),
                          ValueListenableBuilder<double>(
                            valueListenable: game.rage,
                            builder: (_, rage, _) => _Bar(
                              value: rage,
                              height: 14,
                              icon: Icons.local_fire_department,
                              colors: rage >= 1
                                  ? const [
                                      Color(0xFFFFE08A),
                                      _rageFull,
                                      Color(0xFFC96A00)
                                    ]
                                  : const [
                                      Color(0xFFD9A8FF),
                                      _rageColor,
                                      Color(0xFF6A2DB8)
                                    ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _RoundButton(icon: Icons.pause_rounded, onTap: game.pauseGame),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Stat(
                        icon: Icons.flag_rounded,
                        notifier: game.wave,
                        prefix: '${game.stage.label} · WAVE '),
                    _Stat(
                        icon: Icons.whatshot,
                        notifier: game.kills,
                        color: const Color(0xFFFF8A65)),
                    _Stat(
                        icon: Icons.monetization_on,
                        notifier: game.gold,
                        color: AppTheme.gold),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                    alignment: Alignment.centerLeft,
                    child: _WeaponChip(game: game)),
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
                left: 14, right: 130, bottom: 44, child: _BossBar(game: game)),
            Positioned(
                right: 8, bottom: 28, child: _SkillButton(game: game)),
          ],
        ),
      ),
    );
  }
}

/// Framed gradient bar with an icon badge.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.height,
    required this.icon,
    required this.colors,
    this.label,
  });
  final double value;
  final double height;
  final IconData icon;
  final List<Color> colors;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: colors[0], size: height * 0.95, shadows: const [
          Shadow(blurRadius: 4, color: Colors.black),
        ]),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: const Color(0xCC0E0A16),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                  color: AppTheme.gold.withValues(alpha: 0.75), width: 1.5),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: value.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 200),
                  builder: (_, v, _) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: v,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: colors,
                        ),
                      ),
                    ),
                  ),
                ),
                // Glass highlight.
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: height * 0.3,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                ),
                if (label != null)
                  Center(
                    child: Text(label!,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            shadows: [Shadow(blurRadius: 3)])),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A2D57), Color(0xFF17112A)],
          ),
          border: Border.all(color: AppTheme.gold, width: 1.5),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
        ),
        child: Icon(icon, color: AppTheme.gold),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.icon,
      required this.notifier,
      this.prefix = '',
      this.color = Colors.white});
  final IconData icon;
  final ValueNotifier<int> notifier;
  final String prefix;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xB30E0A16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ValueListenableBuilder<int>(
          valueListenable: notifier,
          builder: (_, v, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text('$prefix$v',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, letterSpacing: 0.5)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Current weapon with its live animated icon.
class _WeaponChip extends StatefulWidget {
  const _WeaponChip({required this.game});
  final KnightGame game;

  @override
  State<_WeaponChip> createState() => _WeaponChipState();
}

class _WeaponChipState extends State<_WeaponChip>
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
    return ValueListenableBuilder<WeaponDef>(
      valueListenable: widget.game.weapon,
      builder: (_, w, _) {
        final c = w.rarity.color;
        return Container(
          padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(colors: [
              c.withValues(alpha: 0.35),
              const Color(0xB30E0A16),
            ]),
            border: Border.all(color: c, width: 1.5),
            boxShadow: [
              BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 10)
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: Color(0xCC0E0A16)),
                clipBehavior: Clip.antiAlias,
                child: RepaintBoundary(
                  child: CustomPaint(painter: _WeaponIcon(w, _clock)),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(w.name,
                      style: TextStyle(
                          color: c,
                          fontWeight: FontWeight.w900,
                          fontSize: 13)),
                  Text(
                      '${w.rarity.label.toUpperCase()}'
                      '${w.element == WeaponElement.none ? '' : ' · ${w.element.label.toUpperCase()}'}',
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        );
      },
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
                      width: 86,
                      height: 86,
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
                        width: 74,
                        height: 74,
                        child: CircularProgressIndicator(
                          value: rage.clamp(0, 1),
                          strokeWidth: 5,
                          strokeCap: StrokeCap.round,
                          color: ready ? Colors.white : _rageColor,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                      Icon(Icons.flash_on_rounded,
                          size: 42, color: ready ? Colors.white : Colors.white38),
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

/// Boss name and health, shown only while a boss is alive.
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
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(game.bossName.toUpperCase(),
                  style: const TextStyle(
                      color: Color(0xFFFF6B5E),
                      fontSize: 14,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 4)])),
              const SizedBox(height: 4),
              Container(
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xCC14080A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFB02E), width: 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v.clamp(0.0, 1.0),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xFF8E0E1A), Color(0xFFFF4D3A)]),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
