import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';

/// Jerarquía sellada de eventos de autenticación (Guía 02 y Guía 03).
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Inicia la suscripción al stream de sesión y verifica si hay usuario activo.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Solicitud de inicio de sesión con correo y contraseña.
final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

/// Solicitud de registro de una nueva cuenta (siempre rol [UserRole.requester]).
final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.displayName,
    required this.office,
  });

  final String email;
  final String password;
  final String displayName;
  final String office;

  @override
  List<Object?> get props => [email, password, displayName, office];
}

/// Solicitud de cierre de sesión.
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Solicitud de envío de enlace de recuperación de contraseña.
final class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

/// Actualización del perfil (nombre y pabellón/oficina) desde la pestaña Perfil.
final class AuthProfileUpdated extends AuthEvent {
  const AuthProfileUpdated({
    required this.displayName,
    required this.office,
  });

  final String displayName;
  final String office;

  @override
  List<Object?> get props => [displayName, office];
}

/// Evento interno emitido cuando cambia el stream de sesión del repositorio.
final class AuthUserStreamChanged extends AuthEvent {
  const AuthUserStreamChanged(this.user);

  final AppUser? user;

  @override
  List<Object?> get props => [user];
}
