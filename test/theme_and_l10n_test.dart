import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/l10n/locale_cubit.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_cubit.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Bloque 1 — Tema Material 3 y Persistencia', () {
    test('ThemeCubit recorre ciclo claro -> oscuro -> sistema y persiste color semilla', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedThemePreferences(await SharedPreferences.getInstance());
      final cubit = ThemeCubit(
        initialMode: ThemeMode.light,
        preferences: prefs,
      );
      addTearDown(cubit.close);

      await cubit.cycleMode();
      expect(cubit.state.mode, ThemeMode.dark);
      expect(await prefs.loadMode(), ThemeMode.dark);

      await cubit.cycleMode();
      expect(cubit.state.mode, ThemeMode.system);

      final blueSeed = AppTheme.availableSeeds[1].color;
      await cubit.setSeedColor(blueSeed);
      expect(cubit.state.seedColor, blueSeed);
      expect((await prefs.loadSeedColor()).toARGB32(), blueSeed.toARGB32());
    });

    test('SharedThemePreferences recupera valor seguro ante dato corrupto', () async {
      SharedPreferences.setMockInitialValues({'rcu_theme_mode_v1': 'invalido'});
      final prefs = SharedThemePreferences(await SharedPreferences.getInstance());
      expect(await prefs.loadMode(), ThemeMode.system);
    });
  });

  group('Bloque 1 — Internacionalización Trilingüe (ES / QU / EN)', () {
    test('LocaleCubit cambia y persiste Español -> Quechua -> Inglés', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedLocalePreferences(await SharedPreferences.getInstance());
      final cubit = LocaleCubit(preferences: prefs);
      addTearDown(cubit.close);

      expect(cubit.state, AppLanguage.es);

      await cubit.cycleLanguage();
      expect(cubit.state, AppLanguage.qu);
      expect(await prefs.loadLanguage(), AppLanguage.qu);

      await cubit.cycleLanguage();
      expect(cubit.state, AppLanguage.en);
      expect(await prefs.loadLanguage(), AppLanguage.en);

      await cubit.cycleLanguage();
      expect(cubit.state, AppLanguage.es);
    });

    test('AppStrings entrega traducciones no vacías en los 3 idiomas', () {
      for (final lang in AppLanguage.values) {
        final s = AppStrings(lang);
        expect(s.loginTitle, isNotEmpty);
        expect(s.registerTitle, isNotEmpty);
        expect(s.profileTitle, isNotEmpty);
        expect(s.odsBadge, isNotEmpty);
        expect(s.roleLabel('requester'), isNotEmpty);
        expect(s.roleLabel('technician'), isNotEmpty);
        expect(s.roleLabel('admin'), isNotEmpty);
        expect(s.statusLabel('pending'), isNotEmpty);
        expect(s.statusLabel('closed'), isNotEmpty);
        expect(s.areaLabel('network'), isNotEmpty);
        expect(s.areaLabel('hardware'), isNotEmpty);
      }

      // Verifica términos auténticos en Quechua cusqueño
      const qu = AppStrings(AppLanguage.qu);
      expect(qu.loginTitle, 'Yaykuy');
      expect(qu.signOut, 'Lluqsiy');
      expect(qu.roleLabel('technician'), 'RCU Allichaq');
    });
  });
}
