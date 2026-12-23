import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';

/// Controlador BLoC de autenticación y roles (Guía 03 + RBAC del Proyecto Integrador).
///
/// Escucha [AuthRepository.authStateChanges] y notifica a `GoRouter` cada vez
/// que el usuario inicia sesión, cambia de rol/perfil o cierra sesión.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.repository}) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    on<AuthProfileUpdated>(_onProfileUpdated);
    on<AuthUserStreamChanged>(_onUserStreamChanged);
  }

  final AuthRepository repository;
  StreamSubscription<AppUser?>? _authSubscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await _authSubscription?.cancel();
    _authSubscription = repository.authStateChanges.listen(
      (user) => add(AuthUserStreamChanged(user)),
    );
    final current = repository.currentUser;
    if (current != null) {
      emit(AuthAuthenticated(user: current));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  void _onUserStreamChanged(
    AuthUserStreamChanged event,
    Emitter<AuthState> emit,
  ) {
    final user = event.user;
    if (user != null) {
      emit(AuthAuthenticated(user: user));
    } else if (state is AuthAuthenticated) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await repository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(user: user));
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
    } catch (_) {
      emit(const AuthUnauthenticated(errorMessage: AuthMessages.unknown));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await repository.registerWithEmailAndPassword(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
        office: event.office,
      );
      emit(AuthAuthenticated(user: user));
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
    } catch (_) {
      emit(const AuthUnauthenticated(errorMessage: AuthMessages.unknown));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final previousUser =
        state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;
    try {
      await repository.signOut();
      emit(const AuthUnauthenticated());
    } on AuthException catch (e) {
      if (previousUser != null) {
        emit(AuthAuthenticated(user: previousUser, infoMessage: e.message));
      } else {
        emit(AuthUnauthenticated(errorMessage: e.message));
      }
    }
  }

  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await repository.sendPasswordResetEmail(event.email);
      emit(
        const AuthUnauthenticated(
          infoMessage: 'Se envió un enlace de recuperación a tu correo.',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
    } catch (_) {
      emit(const AuthUnauthenticated(errorMessage: AuthMessages.unknown));
    }
  }

  Future<void> _onProfileUpdated(
    AuthProfileUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    try {
      final updated = await repository.updateProfile(
        displayName: event.displayName,
        office: event.office,
      );
      emit(
        AuthAuthenticated(
          user: updated,
          infoMessage: 'Perfil actualizado correctamente.',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthAuthenticated(user: current.user, infoMessage: e.message));
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    return super.close();
  }
}
