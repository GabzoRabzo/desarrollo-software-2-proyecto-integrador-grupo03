import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:rcu_movil_unsaac/app.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/l10n/locale_cubit.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Punto de entrada de **RCU Móvil UNSAAC**.
///
/// 1. Carga preferencias locales persistidas (tema e idioma ES/QU/EN).
/// 2. Intenta inicializar Firebase si el proyecto ya tiene `google-services.json`
///    configurado; en caso contrario arranca limpiamente en modo local de demo.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final themePrefs = SharedThemePreferences(prefs);
  final localePrefs = SharedLocalePreferences(prefs);

  final initialThemeMode = await themePrefs.loadMode();
  final initialSeedColor = await themePrefs.loadSeedColor();
  final initialLanguage = await localePrefs.loadLanguage();

  FirebaseStatus firebaseStatus;
  try {
    await Firebase.initializeApp();
    firebaseStatus = const FirebaseStatus.ready();
  } catch (e) {
    firebaseStatus = FirebaseStatus.notConfigured(detail: e.toString());
  }

  runApp(
    RcuMovilApp(
      firebaseStatus: firebaseStatus,
      themePreferences: themePrefs,
      localePreferences: localePrefs,
      initialThemeMode: initialThemeMode,
      initialSeedColor: initialSeedColor,
      initialLanguage: initialLanguage,
    ),
  );
}
