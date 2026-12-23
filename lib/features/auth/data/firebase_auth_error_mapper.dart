import 'package:rcu_movil_unsaac/features/auth/domain/entities/auth_failure.dart';

/// Traduce los códigos nativos de `FirebaseAuthException` a [AuthException]
/// sin filtrar detalles técnicos internos al usuario final (Guía 03 y Guía 09).
abstract final class FirebaseAuthErrorMapper {
  static AuthException fromCode(String code) {
    return switch (code) {
      'invalid-email' => const AuthException(
          reason: AuthFailureReason.invalidEmail,
          message: AuthMessages.invalidEmail,
        ),
      'user-not-found' => const AuthException(
          reason: AuthFailureReason.userNotFound,
          message: AuthMessages.userNotFound,
        ),
      'wrong-password' => const AuthException(
          reason: AuthFailureReason.wrongPassword,
          message: AuthMessages.wrongPassword,
        ),
      'invalid-credential' || 'INVALID_LOGIN_CREDENTIALS' =>
        const AuthException(
          reason: AuthFailureReason.invalidCredentials,
          message: AuthMessages.invalidCredentials,
        ),
      'email-already-in-use' => const AuthException(
          reason: AuthFailureReason.emailAlreadyInUse,
          message: AuthMessages.emailAlreadyInUse,
        ),
      'weak-password' => const AuthException(
          reason: AuthFailureReason.weakPassword,
          message: AuthMessages.weakPassword,
        ),
      'too-many-requests' => const AuthException(
          reason: AuthFailureReason.tooManyRequests,
          message: AuthMessages.tooManyRequests,
        ),
      'network-request-failed' => const AuthException(
          reason: AuthFailureReason.networkError,
          message: AuthMessages.networkError,
        ),
      _ => const AuthException(
          reason: AuthFailureReason.unknown,
          message: AuthMessages.unknown,
        ),
    };
  }
}
