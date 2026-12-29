import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/configs/character_config.dart';
import '../data/configs/stage_config.dart';
import '../data/configs/weapon_config.dart';

/// Local persistence (SharedPreferences): banked gold, owned heroes and the
/// selected hero. Survives app restarts.
class SaveService {
  SaveService._();
  static final SaveService instance = SaveService._();

  static const _kGold = 'gold';
  static const _kOwned = 'owned_characters';
  static const _kSelected = 'selected_character';
  static const _kCleared = 'stages_cleared';
  static const _kWeapon = 'weapon';

  late SharedPreferences _prefs;
  final ValueNotifier<int> gold = ValueNotifier(0);
  final ValueNotifier<String> selectedId = ValueNotifier(Heroes.knight.id);
  final Set<String> owned = {Heroes.knight.id};

  /// How many stages have been cleared; stage N is playable when N <= this.
  final ValueNotifier<int> cleared = ValueNotifier(0);

  /// Weapon the hero keeps between stages.
  WeaponDef weapon = Weapons.ironSword;

  bool isUnlocked(StageDef s) => s.global <= cleared.value;
  bool isCleared(StageDef s) => s.global < cleared.value;

  Future<void> clearStage(StageDef s) async {
    if (s.global < cleared.value) return;
    cleared.value = s.global + 1;
    await _prefs.setInt(_kCleared, cleared.value);
  }

  Future<void> keepWeapon(WeaponDef w) async {
    weapon = w;
    await _prefs.setString(_kWeapon, w.id);
  }

  CharacterDef get selected => Heroes.byId(selectedId.value);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    gold.value = _prefs.getInt(_kGold) ?? 0;
    owned.addAll(_prefs.getStringList(_kOwned) ?? const []);
    cleared.value =
        (_prefs.getInt(_kCleared) ?? 0).clamp(0, Stages.all.length);
    final wid = _prefs.getString(_kWeapon);
    weapon = Weapons.all
        .firstWhere((w) => w.id == wid, orElse: () => Weapons.ironSword);
    final sel = _prefs.getString(_kSelected);
    if (sel != null && owned.contains(sel)) selectedId.value = sel;
  }

  Future<void> addGold(int amount) async {
    if (amount <= 0) return;
    gold.value += amount;
    await _prefs.setInt(_kGold, gold.value);
  }

  bool owns(CharacterDef c) => owned.contains(c.id);

  /// Returns false when there is not enough gold.
  Future<bool> buy(CharacterDef c) async {
    if (owns(c)) return true;
    if (gold.value < c.price) return false;
    gold.value -= c.price;
    owned.add(c.id);
    await _prefs.setInt(_kGold, gold.value);
    await _prefs.setStringList(_kOwned, owned.toList());
    await select(c);
    return true;
  }

  Future<void> select(CharacterDef c) async {
    if (!owns(c)) return;
    selectedId.value = c.id;
    await _prefs.setString(_kSelected, c.id);
  }
}
