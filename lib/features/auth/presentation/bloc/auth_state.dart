import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';

/// Jerarquía sellada de estados de sesión para `switch` exhaustivo en UI y `GoRouter`.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial antes de comprobar si existe una sesión previa.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Operación asíncrona de autenticación en curso (login, registro, reset).
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Sesión válida con usuario y rol ([AppUser.role]) resueltos.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.user,
    this.infoMessage,
  });

  final AppUser user;
  final String? infoMessage;

  @override
  List<Object?> get props => [user, infoMessage];
}

/// Sin sesión activa; puede transportar un mensaje de error o confirmación de reset.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({
    this.errorMessage,
    this.infoMessage,
  });

  final String? errorMessage;
  final String? infoMessage;

  @override
  List<Object?> get props => [errorMessage, infoMessage];
}
