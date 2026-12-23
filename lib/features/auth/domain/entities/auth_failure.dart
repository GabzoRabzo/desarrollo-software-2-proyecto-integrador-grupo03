import 'package:equatable/equatable.dart';

/// Taxonomía de fallos de autenticación independientes del proveedor (Guía 03).
enum AuthFailureReason {
  invalidEmail,
  userNotFound,
  wrongPassword,
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  tooManyRequests,
  networkError,
  unknown,
}

/// Excepción de dominio que desacopla los códigos nativos de Firebase de la UI.
class AuthException extends Equatable implements Exception {
  const AuthException({
    required this.reason,
    required this.message,
  });

  final AuthFailureReason reason;
  final String message;

  @override
  List<Object?> get props => [reason, message];
}

/// Mensajes estables en español para los errores de autenticación.
abstract final class AuthMessages {
  static const String invalidEmail =
      'El formato del correo electrónico no es válido.';
  static const String userNotFound =
      'No existe una cuenta registrada con ese correo.';
  static const String wrongPassword =
      'La contraseña ingresada es incorrecta.';
  static const String invalidCredentials =
      'Correo o contraseña incorrectos. Verifica tus credenciales.';
  static const String emailAlreadyInUse =
      'Ya existe una cuenta registrada con este correo.';
  static const String weakPassword =
      'La contraseña es demasiado débil (mínimo 6 caracteres).';
  static const String tooManyRequests =
      'Demasiados intentos fallidos. Espera unos minutos e inténtalo nuevamente.';
  static const String networkError =
      'No hay conexión con el servidor de autenticación. Revisa tu red.';
  static const String unknown =
      'Ocurrió un error inesperado al autenticar. Intenta nuevamente.';
}
