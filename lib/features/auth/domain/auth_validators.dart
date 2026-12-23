import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';

/// Validadores puros de formularios de autenticación (multilingües ES/QU/EN).
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? validateEmail(String? value, AppStrings strings) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return strings.errEmailRequired;
    if (!_emailRegex.hasMatch(trimmed)) return strings.errEmailInvalid;
    return null;
  }

  static String? validatePassword(String? value, AppStrings strings) {
    if (value == null || value.length < 6) {
      return strings.errPasswordShort;
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String password,
    AppStrings strings,
  ) {
    if (value != password) return strings.errPasswordMismatch;
    return null;
  }

  static String? validateDisplayName(String? value, AppStrings strings) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 3) return strings.errNameShort;
    return null;
  }

  static String? validateOffice(String? value, AppStrings strings) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 2) return strings.errOfficeRequired;
    return null;
  }
}
