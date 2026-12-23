import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_preferences.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_state.dart';

/// Cubit responsable del cambio y persistencia del tema visual Material 3.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit({
    ThemeMode initialMode = ThemeMode.system,
    Color initialSeedColor = AppTheme.defaultSeed,
    this.preferences,
  }) : super(ThemeState(mode: initialMode, seedColor: initialSeedColor));

  final ThemePreferences? preferences;

  /// Recorre el ciclo: Claro -> Oscuro -> Sistema.
  Future<void> cycleMode() async {
    final nextMode = switch (state.mode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
      ThemeMode.system => ThemeMode.light,
    };
    await setMode(nextMode);
  }

  /// Establece explícitamente el modo visual y lo persiste si hay almacén.
  Future<void> setMode(ThemeMode mode) async {
    emit(state.copyWith(mode: mode));
    await preferences?.saveMode(mode);
  }

  /// Cambia el color semilla Material 3 y persiste la preferencia.
  Future<void> setSeedColor(Color color) async {
    emit(state.copyWith(seedColor: color));
    await preferences?.saveSeedColor(color);
  }
}
