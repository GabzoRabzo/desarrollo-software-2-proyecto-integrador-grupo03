import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';

/// Contrato abstracto del servicio de autenticación y perfil de rol.
///
/// Permite intercambiar sin modificar la UI ni el BLoC entre:
/// - `FirebaseAuthRepository` (producción con Firebase Auth + Firestore `users/{uid}`).
/// - `InMemoryAuthRepository` (desarrollo sin red y pruebas rápidas con los 3 roles).
/// - `MockAuthRepository` (pruebas unitarias con `mocktail`).
abstract interface class AuthRepository {
  /// Usuario actualmente autenticado o `null` si no existe sesión activa.
  AppUser? get currentUser;

  /// Flujo reactivo de cambios de sesión (usado por [AuthBloc] y [GoRouter]).
  Stream<AppUser?> get authStateChanges;

  /// Inicia sesión con correo y contraseña, hidratando el rol del usuario.
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Registra un nuevo usuario institucional (nace siempre con rol [UserRole.requester]).
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required String office,
  });

  /// Cierra la sesión actual de forma segura.
  Future<void> signOut();

  /// Envía un correo de restablecimiento de contraseña (requisito obligatorio de Consigna).
  Future<void> sendPasswordResetEmail(String email);

  /// Actualiza nombre visible u oficina del usuario autenticado.
  Future<AppUser> updateProfile({
    required String displayName,
    required String office,
  });
}
