/// Idiomas soportados por RCU Móvil UNSAAC (Consigna: 3 idiomas = nivel Deseable).
///
/// Incluye **Quechua cusqueño** (`qu`) para cumplir el enfoque intercultural
/// valorado en la región Cusco por la EPIIS – UNSAAC.
enum AppLanguage {
  es(code: 'es', shortLabel: 'ES', nativeName: 'Español'),
  qu(code: 'qu', shortLabel: 'QU', nativeName: 'Runasimi (Quechua)'),
  en(code: 'en', shortLabel: 'EN', nativeName: 'English');

  const AppLanguage({
    required this.code,
    required this.shortLabel,
    required this.nativeName,
  });

  final String code;
  final String shortLabel;
  final String nativeName;

  /// Convierte un código persistido (`es`, `qu`, `en`) con respaldo seguro a `es`.
  static AppLanguage fromCode(String? code) {
    return switch (code) {
      'qu' => AppLanguage.qu,
      'en' => AppLanguage.en,
      _ => AppLanguage.es,
    };
  }
}
