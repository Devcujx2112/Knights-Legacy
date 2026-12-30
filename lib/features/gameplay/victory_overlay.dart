import 'package:flutter/material.dart';

import '../../game/knight_game.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/fantasy_widgets.dart';

/// Shown when every wave of the stage has been cleared.
class VictoryOverlay extends StatelessWidget {
  const VictoryOverlay(
      {super.key, required this.game, required this.onNext, required this.onMenu});
  final KnightGame game;

  /// Null on the very last stage.
  final VoidCallback? onNext;
  final VoidCallback onMenu;

  String _fmt(double s) =>
      '${s ~/ 60}:${(s % 60).floor().toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final st = game.stage;
    final w = game.weapon.value;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => ColoredBox(
        color: Colors.black.withValues(alpha: 0.72 * v),
        child: Opacity(
          opacity: v,
          child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
        ),
      ),
      child: Center(
        child: FantasyPanel(
          accent: AppTheme.gold,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: GoldText(st.isBoss ? 'BOSS SLAIN' : 'STAGE CLEAR',
                    size: 30, spacing: 2),
              ),
              const SizedBox(height: 4),
              Text('${st.chapter.name}  ·  ${st.label}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 16),
              _Row(Icons.card_giftcard, 'Stage Reward', '+${st.reward}',
                  color: AppTheme.gold),
              _Row(Icons.monetization_on, 'Gold Earned', '${game.gold.value}',
                  color: AppTheme.gold),
              _Row(Icons.whatshot, 'Kills', '${game.kills.value}'),
              _Row(Icons.auto_awesome, 'Weapon', '${w.name} ${'★' * game.stars.value}',
                  color: w.rarity.color),
              _Row(Icons.timer, 'Time', _fmt(game.elapsed)),
              const SizedBox(height: 20),
              if (onNext != null) ...[
                FantasyButton(
                    label: 'NEXT STAGE',
                    icon: Icons.skip_next_rounded,
                    width: 230,
                    onTap: onNext!),
                const SizedBox(height: 12),
              ] else
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('You have conquered every realm!',
                      style: TextStyle(
                          color: AppTheme.gold, fontWeight: FontWeight.w800)),
                ),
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
