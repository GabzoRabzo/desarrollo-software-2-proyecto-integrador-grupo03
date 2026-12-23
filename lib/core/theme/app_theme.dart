import 'package:flutter/material.dart';

/// Opción seleccionable de color semilla para personalizar el tema Material 3.
class SeedColorOption {
  const SeedColorOption({required this.name, required this.color});

  final String name;
  final Color color;
}

/// Sistema de diseño institucional Material 3 de **RCU Móvil UNSAAC**.
///
/// Reproduce fielmente la identidad visual del Proyecto Integrador de la
/// Unidad I: Granate heráldico UNSAAC (`#7A1B28`), Granate oscuro (`#4F0F19`),
/// Dorado heráldico (`#C9A227`), Dorado suave (`#F7EDCB`), Azul Marino
/// institucional (`#1A365D`), fondo crema (`#F6F3EE`) y tarjetas blancas con
/// borde cálido (`#E7E1D8`). En modo oscuro mantiene el Granate institucional
/// con texto blanco de alto contraste (sin tonos rosados lavados).
abstract final class AppTheme {
  /// Granate institucional UNSAAC (heredado de Unidad I).
  static const Color defaultSeed = Color(0xFF7A1B28);

  /// Granate profundo para gradientes institucionales.
  static const Color primaryDark = Color(0xFF4F0F19);

  /// Azul marino institucional UNSAAC (cabeceras/banners ODS).
  static const Color institutionalNavy = Color(0xFF1A365D);

  /// Dorado heráldico del escudo UNSAAC.
  static const Color heraldicGold = Color(0xFFC9A227);

  /// Dorado suave para indicadores de barra de navegación (Unidad I).
  static const Color goldSoft = Color(0xFFF7EDCB);

  /// Fondo cálido limpio para modo claro (Unidad I).
  static const Color lightScaffoldBg = Color(0xFFF6F3EE);

  /// Borde sutil cálido para tarjetas en modo claro (Unidad I).
  static const Color lightBorder = Color(0xFFE7E1D8);

  /// Gradiente vertical de la barra lateral institucional (Unidad I).
  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF8A2030), Color(0xFF5C1220), Color(0xFF3E0B15)],
  );

  /// Gradiente diagonal para cabeceras institucionales y login (Unidad I).
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8A2030), Color(0xFF4F0F19)],
  );

  /// Gradiente oscuro elegante para banners ODS 9 (Unidad I).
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
      onPrimary: Colors.white,
      secondary: institutionalNavy,
      tertiary: heraldicGold,
    );
    return _buildTheme(scheme, isDark: false);
  }

  /// Construye el tema oscuro preservando el Granate institucional sin rosados.
  static ThemeData dark({Color seedColor = defaultSeed}) {
    final base = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: seedColor == defaultSeed ? const Color(0xFFA82839) : seedColor,
      onPrimary: Colors.white,
      secondary: heraldicGold,
      onSecondary: const Color(0xFF1A1405),
      surface: const Color(0xFF14161A),
      surfaceContainerLow: const Color(0xFF1D2027),
      surfaceContainer: const Color(0xFF232730),
      surfaceContainerHighest: const Color(0xFF2B303B),
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final appBarBg = isDark ? const Color(0xFF4F0F19) : scheme.primary;
    const appBarFg = Colors.white;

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
        iconTheme: const IconThemeData(color: appBarFg),
        titleTextStyle: const TextStyle(
          color: appBarFg,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isDark
                ? scheme.outlineVariant.withValues(alpha: 0.35)
                : lightBorder,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? scheme.surfaceContainer : Colors.white,
        elevation: 4,
        indicatorColor:
            isDark ? scheme.primary.withValues(alpha: 0.35) : goldSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      // Objetivos táctiles de al menos 48 dp de altura (requisito de accesibilidad)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? scheme.surfaceContainerHighest : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isDark ? scheme.outlineVariant : lightBorder,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: scheme.primary,
            width: 2,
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
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
