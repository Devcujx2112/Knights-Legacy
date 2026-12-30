import 'package:flutter/material.dart';

import '../../data/configs/weapon_config.dart';
import '../../game/rendering/weapon_painter.dart';
import '../../shared/theme/app_theme.dart';

/// Catalogue of every weapon with its live animated look and stats.
/// (Unlock status/mastery arrive with the save system.)
class WeaponCollectionScreen extends StatefulWidget {
  const WeaponCollectionScreen({super.key});

  @override
  State<WeaponCollectionScreen> createState() => _State();
}

class _State extends State<WeaponCollectionScreen>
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('WEAPON COLLECTION',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        backgroundColor: AppTheme.bg,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.76,
        ),
        itemCount: Weapons.all.length,
        itemBuilder: (_, i) => _WeaponCard(Weapons.all[i], _clock),
      ),
    );
  }
}

class _WeaponCard extends StatelessWidget {
  const _WeaponCard(this.w, this.clock);
  final WeaponDef w;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final c = w.rarity.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.withValues(alpha: 0.8), width: 1.5),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.withValues(alpha: 0.22), AppTheme.panel],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _WeaponPreview(w, clock),
                ),
              ),
            ),
            Text(w.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: c, fontWeight: FontWeight.w900, fontSize: 15)),
            Text(
                '${w.rarity.label} · ${w.type.label}'
                ' · ${w.element.label}',
                style: const TextStyle(fontSize: 12, color: Colors.white70)),
            const SizedBox(height: 4),
            Text(
                'DMG x${w.damageMult.toStringAsFixed(2)}   '
                'SPD x${(1 / w.type.cooldownMult).toStringAsFixed(2)}   '
                'RNG x${w.type.rangeMult.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 11)),
            Text('Skill: ${w.skill.label}',
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w800)),
            Text(w.lightning ? 'Chains to nearby enemies' : w.element.effect,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: w.fxColor)),
          ],
        ),
      ),
    );
  }
}

class _WeaponPreview extends CustomPainter {
  _WeaponPreview(this.w, this.clock) : super(repaint: clock);
  final WeaponDef w;
  final Animation<double> clock;
  static final WeaponPainter _painter = WeaponPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * 3600;
    final scale = (size.shortestSide / 62).clamp(1.0, 2.6);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.7);
    canvas.scale(scale);
    canvas.translate(-w.type.length / 2 + 2, 0);
    _painter.paint(canvas, w, t);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WeaponPreview old) => old.w != w;
}
