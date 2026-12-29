import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/configs/character_config.dart';
import '../../game/rendering/humanoid_painter.dart';
import '../../services/save_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/fantasy_widgets.dart';

/// Hero shop: spend banked gold to unlock heroes, then pick one to play.
class CharacterScreen extends StatefulWidget {
  const CharacterScreen({super.key});

  @override
  State<CharacterScreen> createState() => _CharacterScreenState();
}

class _CharacterScreenState extends State<CharacterScreen>
    with SingleTickerProviderStateMixin {
  final _save = SaveService.instance;
  late final AnimationController _clock = AnimationController(
      vsync: this, duration: const Duration(seconds: 3600))
    ..forward();

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  Future<void> _onTap(CharacterDef c) async {
    if (_save.owns(c)) {
      await _save.select(c);
    } else {
      final ok = await _save.buy(c);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          duration: const Duration(seconds: 2),
          backgroundColor: ok ? const Color(0xFF1F6B3A) : const Color(0xFF7A1F1F),
          content: Text(ok
              ? '${c.name} unlocked!'
              : 'Not enough gold: need ${c.price - _save.gold.value} more'),
        ));
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: CustomPaint(painter: EmberBackdrop(_clock))),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: AppTheme.gold),
                      ),
                      const Expanded(child: GoldText('HEROES', size: 28)),
                      GoldBalance(gold: _save.gold),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                    itemCount: Heroes.all.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final c = Heroes.all[i];
                      return _HeroCard(
                        c: c,
                        clock: _clock,
                        owned: _save.owns(c),
                        selected: _save.selectedId.value == c.id,
                        affordable: _save.gold.value >= c.price,
                        onTap: () => _onTap(c),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.c,
    required this.clock,
    required this.owned,
    required this.selected,
    required this.affordable,
    required this.onTap,
  });
  final CharacterDef c;
  final Animation<double> clock;
  final bool owned;
  final bool selected;
  final bool affordable;
  final VoidCallback onTap;

  String _pct(double v) => '${v >= 1 ? '+' : ''}${((v - 1) * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final stats = <(String, String)>[
      if (c.hp != 1) ('HP', _pct(c.hp)),
      if (c.damage != 1) ('DMG', _pct(c.damage)),
      if (c.attackSpeed != 1) ('ATK SPD', _pct(c.attackSpeed)),
      if (c.moveSpeed != 1) ('MOVE', _pct(c.moveSpeed)),
      if (c.crit != 0) ('CRIT', '+${(c.crit * 100).round()}%'),
    ];
    return Container(
      height: 166,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [
          c.accent.withValues(alpha: selected ? 0.45 : 0.22),
          const Color(0xE617112A),
        ]),
        border: Border.all(
            color: selected ? AppTheme.gold : c.accent.withValues(alpha: 0.7),
            width: selected ? 2.5 : 1.5),
        boxShadow: selected
            ? [
                BoxShadow(
                    color: AppTheme.gold.withValues(alpha: 0.4), blurRadius: 18)
              ]
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 118,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: HeroPortrait(c.style, clock, dim: !owned),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name.toUpperCase(),
                      style: TextStyle(
                          color: c.accent,
                          fontSize: 18,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w900)),
                  Text(c.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (stats.isEmpty) const _Tag('BALANCED', 'x1'),
                      for (final s in stats) _Tag(s.$1, s.$2),
                    ],
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _ActionButton(
                      owned: owned,
                      selected: selected,
                      affordable: affordable,
                      price: c.price,
                      onTap: onTap,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final bad = value.startsWith('-');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('$label $value',
          style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: bad ? const Color(0xFFFF8A80) : const Color(0xFF9BE7A8))),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.owned,
    required this.selected,
    required this.affordable,
    required this.price,
    required this.onTap,
  });
  final bool owned;
  final bool selected;
  final bool affordable;
  final int price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: AppTheme.gold, size: 18),
          SizedBox(width: 6),
          Text('SELECTED',
              style: TextStyle(
                  color: AppTheme.gold,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
        ],
      );
    }
    final buy = !owned;
    final enabled = owned || affordable;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: !enabled
                ? const [Color(0xFF4A4458), Color(0xFF2E2A3A)]
                : buy
                    ? const [Color(0xFFFFE58A), Color(0xFFD9931A)]
                    : const [Color(0xFF5B4A8A), Color(0xFF2F2348)],
          ),
          border: Border.all(
              color: enabled ? AppTheme.gold : Colors.white24, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (buy) ...[
              Icon(Icons.monetization_on,
                  size: 17,
                  color: enabled ? const Color(0xFF2A1705) : Colors.white54),
              const SizedBox(width: 5),
            ],
            Text(buy ? '$price' : 'SELECT',
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: !enabled
                        ? Colors.white54
                        : buy
                            ? const Color(0xFF2A1705)
                            : Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// Animated hero portrait drawn with the in-game character painter.
class HeroPortrait extends CustomPainter {
  HeroPortrait(this.style, this.clock, {this.dim = false})
      : super(repaint: clock);
  final HumanoidStyle style;
  final Animation<double> clock;
  final bool dim;
  final HumanoidPainter _hero = HumanoidPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * 3600;
    final s = size.height / 100;
    canvas.save();
    if (dim) {
      canvas.saveLayer(Offset.zero & size,
          Paint()..color = const Color(0x99FFFFFF));
    }
    canvas.translate(size.width / 2, size.height * 0.92);
    canvas.scale(s);
    _hero.paint(
      canvas,
      style,
      facing: math.pi / 2 - 0.5,
      walk: t * 3,
      moving: false,
      weaponAngle: -1.05 + math.sin(t * 1.2) * 0.06,
    );
    if (dim) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(HeroPortrait old) => old.style != style || old.dim != dim;
}
