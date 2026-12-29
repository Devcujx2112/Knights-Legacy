import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../data/configs/character_config.dart';
import '../../data/configs/weapon_config.dart';
import '../../game/rendering/humanoid_painter.dart';
import '../../services/save_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/fantasy_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: CustomPaint(painter: EmberBackdrop(_clock))),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14, top: 4),
                    child: GoldBalance(gold: SaveService.instance.gold),
                  ),
                ),
                const Spacer(),
                const GoldText("KNIGHT'S",
                    size: 54, spacing: 5, align: TextAlign.center),
                const SizedBox(height: 4),
                const GoldText('LEGACY',
                    size: 54, spacing: 12, align: TextAlign.center),
                const SizedBox(height: 6),
                Text('SURVIVE  ·  SLAY  ·  ASCEND',
                    style: TextStyle(
                        color: AppTheme.gold.withValues(alpha: 0.75),
                        letterSpacing: 4,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
                Expanded(
                  flex: 9,
                  child: RepaintBoundary(
                    child: CustomPaint(
                        size: Size.infinite, painter: _HeroPainter(_clock, SaveService.instance.selectedId)),
                  ),
                ),
                FantasyButton(
                  label: 'PLAY',
                  icon: Icons.play_arrow_rounded,
                  onTap: () => Navigator.of(context).pushNamed(Routes.stages),
                ),
                const SizedBox(height: 14),
                FantasyButton(
                  label: 'HEROES',
                  icon: Icons.shield_rounded,
                  primary: false,
                  width: 270,
                  onTap: () =>
                      Navigator.of(context).pushNamed(Routes.characters),
                ),
                const SizedBox(height: 10),
                FantasyButton(
                  label: 'WEAPON COLLECTION',
                  icon: Icons.auto_awesome,
                  primary: false,
                  width: 270,
                  onTap: () => Navigator.of(context).pushNamed(Routes.weapons),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The knight on a glowing pedestal, drawn with the in-game painter.
class _HeroPainter extends CustomPainter {
  _HeroPainter(this.clock, this.selected)
      : super(repaint: Listenable.merge([clock, selected]));
  final Animation<double> clock;
  final ValueListenable<String> selected;
  final HumanoidPainter _hero = HumanoidPainter();
  final Paint _p = Paint();
  static final WeaponDef _weapon =
      Weapons.all.firstWhere((w) => w.id == 'flame_sword');

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * 3600;
    final s = (size.height / 105).clamp(2.0, 5.0);
    final feet = Offset(size.width / 2, size.height * 0.82);
    // Pedestal glow rings.
    for (var i = 3; i >= 1; i--) {
      _p
        ..style = PaintingStyle.fill
        ..color = Color.fromRGBO(
            255, 200, 90, 0.07 * i + 0.02 * math.sin(t * 2));
      canvas.drawOval(
          Rect.fromCenter(
              center: feet, width: s * (26 + i * 16), height: s * (8 + i * 5)),
          _p);
    }
    _p
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppTheme.gold.withValues(alpha: 0.7);
    canvas.drawOval(
        Rect.fromCenter(center: feet, width: s * 62, height: s * 20), _p);
    _p.style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(feet.dx, feet.dy);
    canvas.scale(s);
    _hero.paint(
      canvas,
      Heroes.byId(selected.value).style,
      facing: math.pi / 2 - 0.5,
      walk: t * 3,
      moving: false,
      weaponAngle: -1.05 + math.sin(t * 1.2) * 0.06,
      weapon: _weapon,
      time: t,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroPainter old) => false;
}
