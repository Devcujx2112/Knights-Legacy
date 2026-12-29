import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../data/configs/stage_config.dart';
import '../../game/knight_game.dart';
import '../../services/save_service.dart';
import 'game_over_overlay.dart';
import 'hud_overlay.dart';
import 'pause_overlay.dart';
import 'victory_overlay.dart';

/// Hosts the Flame game for one stage and wires its Flutter overlays.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.stage});
  final StageDef stage;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  late StageDef _stage = widget.stage;
  late KnightGame _game = _newGame();

  KnightGame _newGame() {
    final save = SaveService.instance;
    final g = KnightGame(
        stage: _stage, character: save.selected, startWeapon: save.weapon);
    g.onCleared = () => save.clearStage(g.stage);
    // Runs once per stage, on victory, death or quit.
    g.onBank = (gold) {
      save.addGold(gold);
      // The weapon is kept only if the hero survived the stage.
      if (g.cleared) save.keepWeapon(g.weapon.value);
    };
    return g;
  }

  void _retry() => setState(() => _game = _newGame());

  void _next() {
    final n = _stage.next;
    if (n == null) return _quit();
    setState(() {
      _stage = n;
      _game = _newGame();
    });
  }

  void _quit() {
    _game.bank();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<KnightGame>(
        key: ObjectKey(_game),
        game: _game,
        overlayBuilderMap: {
          KnightGame.overlayHud: (_, g) => HudOverlay(game: g),
          KnightGame.overlayPause: (_, g) => PauseOverlay(
                game: g,
                onQuit: _quit,
              ),
          KnightGame.overlayGameOver: (_, g) => GameOverOverlay(
                game: g,
                onRetry: _retry,
                onMenu: _quit,
              ),
          KnightGame.overlayVictory: (_, g) => VictoryOverlay(
                game: g,
                onNext: g.stage.next == null ? null : _next,
                onMenu: _quit,
              ),
        },
      ),
    );
  }
}
