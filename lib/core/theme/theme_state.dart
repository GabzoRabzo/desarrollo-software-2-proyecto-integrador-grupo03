import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';

/// Estado inmutable del tema activo (modo claro/oscuro/sistema + color semilla).
class ThemeState extends Equatable {
  const ThemeState({
    this.mode = ThemeMode.system,
    this.seedColor = AppTheme.defaultSeed,
  });

  final ThemeMode mode;
  final Color seedColor;

  ThemeState copyWith({
    ThemeMode? mode,
    Color? seedColor,
  }) {
    return ThemeState(
      mode: mode ?? this.mode,
      seedColor: seedColor ?? this.seedColor,
    );
  }

  @override
  List<Object?> get props => [mode, seedColor];
}
