import 'package:flutter/material.dart';

import '../data/configs/stage_config.dart';
import '../features/character/character_screen.dart';
import '../features/gameplay/gameplay_screen.dart';
import '../features/home/home_screen.dart';
import '../features/inventory/weapon_collection_screen.dart';
import '../features/stages/stage_select_screen.dart';

class Routes {
  static const home = '/';
  static const gameplay = '/play';
  static const weapons = '/weapons';
  static const characters = '/characters';
  static const stages = '/stages';

  static Route<dynamic> generate(RouteSettings s) {
    final builder = switch (s.name) {
      gameplay => (BuildContext _) => GameplayScreen(
          stage: s.arguments as StageDef? ?? Stages.all.first),
      stages => (BuildContext _) => const StageSelectScreen(),
      weapons => (BuildContext _) => const WeaponCollectionScreen(),
      characters => (BuildContext _) => const CharacterScreen(),
      _ => (BuildContext _) => const HomeScreen(),
    };
    return PageRouteBuilder<void>(
      settings: s,
      pageBuilder: (c, _, _) => builder(c),
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(a),
          child: child,
        ),
      ),
    );
  }
}
