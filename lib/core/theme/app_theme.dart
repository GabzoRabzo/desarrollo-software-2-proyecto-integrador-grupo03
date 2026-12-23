import 'package:flutter/material.dart';

/// Opción seleccionable de color semilla para personalizar el tema Material 3.
class SeedColorOption {
  const SeedColorOption({required this.name, required this.color});

  final String name;
  final Color color;
}

/// Sistema de diseño institucional Material 3 de **RCU Móvil UNSAAC**.
///
/// Retoma la identidad visual del Proyecto Integrador de la Unidad I:
/// Granate heráldico UNSAAC (`#7A1B28`), Azul Marino institucional (`#1A365D`),
/// Dorado heráldico (`#C9A227`), fondo crema limpio (`#F6F3EE`) y tarjetas
/// blancas con bordes definidos, preservando accesibilidad (>= 48 dp), modo
/// oscuro nativo y personalización por color semilla.
abstract final class AppTheme {
  /// Granate institucional UNSAAC (heredado de Unidad I).
  static const Color defaultSeed = Color(0xFF7A1B28);

  /// Azul marino institucional UNSAAC (usado en cabeceras/banners ODS).
  static const Color institutionalNavy = Color(0xFF1A365D);

  /// Dorado heráldico del escudo UNSAAC.
  static const Color heraldicGold = Color(0xFFC9A227);

  /// Fondo cálido limpio para modo claro (heredado de Unidad I).
  static const Color lightScaffoldBg = Color(0xFFF6F3EE);

  /// Borde sutil cálido para tarjetas en modo claro.
  static const Color lightBorder = Color(0xFFE2DCD2);

  /// Gradiente oscuro elegante para banners ODS 9 y cabecera de perfil.
  static const LinearGradient odsBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D3547), Color(0xFF1A365D)],
  );

  /// Paleta de colores semilla disponibles en el perfil del usuario.
  static const List<SeedColorOption> availableSeeds = [
    SeedColorOption(name: 'Granate UNSAAC', color: Color(0xFF7A1B28)),
    SeedColorOption(name: 'Azul Institucional', color: Color(0xFF1A365D)),
    SeedColorOption(name: 'Verde Fibra RCU', color: Color(0xFF0F766E)),
    SeedColorOption(name: 'Dorado Heráldico', color: Color(0xFFB45309)),
  ];

  /// Construye el tema claro con identidad institucional UNSAAC.
  static ThemeData light({Color seedColor = defaultSeed}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
      primary: seedColor,
      secondary: institutionalNavy,
      tertiary: heraldicGold,
    );
    return _buildTheme(scheme, isDark: false);
  }

  /// Construye el tema oscuro manteniendo la identidad institucional UNSAAC.
  static ThemeData dark({Color seedColor = defaultSeed}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final appBarBg = isDark ? scheme.surfaceContainer : scheme.primary;
    final appBarFg = isDark ? scheme.onSurface : Colors.white;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? scheme.surface : lightScaffoldBg,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        iconTheme: IconThemeData(color: appBarFg),
        titleTextStyle: TextStyle(
          color: appBarFg,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 0.8,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isDark
                ? scheme.outlineVariant.withValues(alpha: 0.45)
                : lightBorder,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? scheme.surfaceContainer : Colors.white,
        elevation: 3,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.28 : 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      // Objetivos táctiles de al menos 48 dp de altura (requisito de accesibilidad)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? scheme.surfaceContainerHighest : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? scheme.outlineVariant : lightBorder,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
