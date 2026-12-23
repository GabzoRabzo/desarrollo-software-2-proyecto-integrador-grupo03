import 'package:flutter/material.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contrato de persistencia para preferencias visuales (modo y color semilla).
abstract interface class ThemePreferences {
  Future<ThemeMode> loadMode();
  Future<void> saveMode(ThemeMode mode);
  Future<Color> loadSeedColor();
  Future<void> saveSeedColor(Color color);
}

/// Implementación basada en [SharedPreferences] tolerante a valores corruptos.
class SharedThemePreferences implements ThemePreferences {
  const SharedThemePreferences(this._prefs);

  final SharedPreferences _prefs;

  static const String _modeKey = 'rcu_theme_mode_v1';
  static const String _seedKey = 'rcu_theme_seed_v1';

  @override
  Future<ThemeMode> loadMode() async {
    final stored = _prefs.getString(_modeKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveMode(ThemeMode mode) async {
    await _prefs.setString(_modeKey, mode.name);
  }

  @override
  Future<Color> loadSeedColor() async {
    final argb = _prefs.getInt(_seedKey);
    if (argb == null) return AppTheme.defaultSeed;
    return Color(argb);
  }

  @override
  Future<void> saveSeedColor(Color color) async {
    await _prefs.setInt(_seedKey, color.toARGB32());
  }
}
