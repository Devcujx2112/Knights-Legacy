import 'package:flutter/material.dart';

import '../../game/knight_game.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/fantasy_widgets.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay(
      {super.key,
      required this.game,
      required this.onRetry,
      required this.onMenu});
  final KnightGame game;
  final VoidCallback onRetry;
  final VoidCallback onMenu;

  String _fmt(double s) {
    final m = s ~/ 60;
    final r = (s % 60).floor().toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final w = game.weapon.value;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => ColoredBox(
        color: Colors.black.withValues(alpha: 0.78 * v),
        child: Opacity(
          opacity: v,
          child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
        ),
      ),
      child: Center(
        child: FantasyPanel(
          accent: const Color(0xFFE5484D),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('DEFEATED',
                  style: TextStyle(
                      fontSize: 36,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFF5A5F),
                      shadows: [Shadow(color: Color(0xFFE5484D), blurRadius: 18)])),
              const SizedBox(height: 18),
              _Row(Icons.whatshot, 'Total Kills', '${game.kills.value}'),
              _Row(Icons.waves, 'Highest Wave', '${game.wave.value}'),
              _Row(Icons.monetization_on, 'Gold Earned', '${game.gold.value}',
                  color: AppTheme.gold),
              _Row(Icons.auto_awesome, 'Weapon', w.name, color: w.rarity.color),
              _Row(Icons.timer, 'Battle Time', _fmt(game.elapsed)),
              const SizedBox(height: 20),
              FantasyButton(
                  label: 'RETRY',
                  icon: Icons.replay_rounded,
                  width: 230,
                  onTap: onRetry),
              const SizedBox(height: 12),
              FantasyButton(
                  label: 'STAGE SELECT',
                  icon: Icons.map_rounded,
                  primary: false,
                  width: 230,
                  onTap: onMenu),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value, {this.color = Colors.white});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color.withValues(alpha: 0.9)),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
