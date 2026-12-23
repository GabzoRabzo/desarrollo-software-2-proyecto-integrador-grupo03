import 'package:flutter/material.dart';

/// Opción seleccionable de color semilla para personalizar el tema Material 3.
class SeedColorOption {
  const SeedColorOption({required this.name, required this.color});

  final String name;
  final Color color;
}

/// Definición centralizada del sistema de diseño Material 3 de RCU Móvil UNSAAC.
///
/// Garantiza accesibilidad (objetivos táctiles mínimos de 48 dp, alto contraste)
/// y soporte completo para modo claro y modo oscuro (Guía 01 y Consigna pág. 5).
abstract final class AppTheme {
  /// Color institucional principal (Guinda UNSAAC).
  static const Color defaultSeed = Color(0xFF7A1C1C);

  /// Paleta de colores semilla disponibles en el perfil del usuario.
  static const List<SeedColorOption> availableSeeds = [
    SeedColorOption(name: 'Guinda UNSAAC', color: Color(0xFF7A1C1C)),
    SeedColorOption(name: 'Azul Red RCU', color: Color(0xFF1D4ED8)),
    SeedColorOption(name: 'Verde Fibra', color: Color(0xFF0F766E)),
    SeedColorOption(name: 'Ámbar Técnico', color: Color(0xFFB45309)),
  ];

  /// Construye el tema claro a partir de [seedColor].
  static ThemeData light({Color seedColor = defaultSeed}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return _buildTheme(scheme);
  }

  /// Construye el tema oscuro a partir de [seedColor].
  static ThemeData dark({Color seedColor = defaultSeed}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(scheme);
  }

  static ThemeData _buildTheme(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      // Objetivos táctiles de al menos 48 dp de altura (requisito de accesibilidad)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
