# Knight's Legacy

Top-down action / survival arena built with **Flutter + Flame** (Dart only).
Flutter handles menus/HUD; gameplay runs in Flame components.

## Run
Flutter 3.47.5 (the version used by this machine via fvm):
```bash
export PATH=$HOME/fvm/versions/3.47.5/bin:$PATH
flutter pub get
flutter run            # Android / iOS device or emulator
flutter analyze
flutter build apk --debug
flutter build ios --no-codesign   # IPA needs signing in Xcode
```

## Phase 1 status (Gameplay Foundation)
Done: Flame game loop, 2400x2400 tiled arena (procedural tiles), knight with
dynamic one-finger joystick (accel/decel, max speed, multi-touch safe), camera
follow + bounds + shake, enemy AI (chase/attack) for Skeleton/Goblin/Orc with
object pool, auto-target arc sword combat with cooldown/crit/damage numbers/slash
effect, player HP, wave system with scaling, Flutter HUD/pause/game-over overlays.

**Placeholders (to be replaced in Phase 5):** all visuals are procedural shapes,
no sprites/audio; ground is a procedural grid, not a Tiled map. Hits use distance/arc
checks rather than Flame hitboxes. DamageText/SlashEffect are not pooled yet.

Not started: weapons, mastery/skills, loot, bosses, save system, other
characters/maps (Phases 2-6).
