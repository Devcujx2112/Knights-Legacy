import 'package:flutter/material.dart';

import '../../game/knight_game.dart';
import '../../shared/widgets/fantasy_widgets.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.game, required this.onQuit});
  final KnightGame game;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.65),
      child: Center(
        child: FantasyPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GoldText('PAUSED', size: 34, spacing: 4),
              const SizedBox(height: 24),
              FantasyButton(
                  label: 'RESUME',
                  icon: Icons.play_arrow_rounded,
                  width: 230,
                  onTap: game.resumeGame),
              const SizedBox(height: 12),
              FantasyButton(
                  label: 'STAGE SELECT',
                  icon: Icons.map_rounded,
                  primary: false,
                  width: 230,
                  onTap: onQuit),
            ],
          ),
        ),
      ),
    );
  }
}
