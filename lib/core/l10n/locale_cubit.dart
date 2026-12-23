import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';

/// Contrato de persistencia para el idioma seleccionado por el usuario.
abstract interface class LocalePreferences {
  Future<AppLanguage> loadLanguage();
  Future<void> saveLanguage(AppLanguage language);
}

/// Implementación en [SharedPreferences] para recordar el idioma entre sesiones.
class SharedLocalePreferences implements LocalePreferences {
  const SharedLocalePreferences(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'rcu_app_language_v1';

  @override
  Future<AppLanguage> loadLanguage() async {
    return AppLanguage.fromCode(_prefs.getString(_key));
  }

  @override
  Future<void> saveLanguage(AppLanguage language) async {
    await _prefs.setString(_key, language.code);
  }
}

/// Cubit que gestiona el cambio de idioma en tiempo real (ES / QU / EN).
class LocaleCubit extends Cubit<AppLanguage> {
  LocaleCubit({
    AppLanguage initialLanguage = AppLanguage.es,
    this.preferences,
  }) : super(initialLanguage);

  final LocalePreferences? preferences;

  /// Cambia el idioma activo y lo persiste localmente.
  Future<void> setLanguage(AppLanguage language) async {
    if (state == language) return;
    emit(language);
    await preferences?.saveLanguage(language);
  }

  /// Cicla rápidamente entre Español -> Quechua -> Inglés.
  Future<void> cycleLanguage() async {
    final next = switch (state) {
      AppLanguage.es => AppLanguage.qu,
      AppLanguage.qu => AppLanguage.en,
      AppLanguage.en => AppLanguage.es,
    };
    await setLanguage(next);
  }
}
