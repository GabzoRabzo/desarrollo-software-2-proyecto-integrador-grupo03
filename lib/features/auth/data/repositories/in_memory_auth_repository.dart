import 'dart:async';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/repositories/auth_repository.dart';

/// Repositorio de autenticación en memoria para desarrollo local y pruebas.
///
/// Incluye 3 cuentas sintéticas pre-registradas (una por cada rol del sistema)
/// para poder probar todos los flujos sin depender de Firebase ni usar datos
/// personales reales (cumpliendo la Sección 4.2 de la Consigna oficial).
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    this.latency = const Duration(milliseconds: 180),
    AppUser? initialUser,
  }) : _currentUser = initialUser {
    _seedDemoAccounts();
  }

  final Duration latency;
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  final Map<String, ({AppUser user, String password})> _accounts = {};

  AppUser? _currentUser;

  /// Cuentas sintéticas de demostración (clave común: `rcu123`).
  static const AppUser demoRequester = AppUser(
    uid: 'demo-req-001',
    email: 'solicitante@unsaac.edu.pe',
    displayName: 'Docente EPIIS (Demo)',
    role: UserRole.requester,
    office: 'Pabellón IN - Aula 304',
  );

  static const AppUser demoTechnician = AppUser(
    uid: 'demo-tec-001',
    email: 'tecnico@unsaac.edu.pe',
    displayName: 'Jairo Rodriguez (Técnico RCU)',
    role: UserRole.technician,
    office: 'Oficina Red de Comunicaciones',
    assignedArea: 'network',
  );

  static const AppUser demoAdmin = AppUser(
    uid: 'demo-adm-001',
    email: 'admin@unsaac.edu.pe',
    displayName: 'Joan Quispe (Jefe RCU)',
    role: UserRole.admin,
    office: 'Jefatura RCU - UNSAAC',
  );

  void _seedDemoAccounts() {
    _accounts[demoRequester.email] = (user: demoRequester, password: 'rcu123');
    _accounts[demoTechnician.email] =
        (user: demoTechnician, password: 'rcu123');
    _accounts[demoAdmin.email] = (user: demoAdmin, password: 'rcu123');
  }

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _delay();
    final key = email.trim().toLowerCase();
    final record = _accounts[key];
    if (record == null || record.password != password) {
      throw const AuthException(
        reason: AuthFailureReason.invalidCredentials,
        message: AuthMessages.invalidCredentials,
      );
    }
    _currentUser = record.user;
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required String office,
  }) async {
    await _delay();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException(
        reason: AuthFailureReason.emailAlreadyInUse,
        message: AuthMessages.emailAlreadyInUse,
      );
    }
    final newUser = AppUser(
      uid: 'local-${DateTime.now().microsecondsSinceEpoch}',
      email: key,
      displayName: displayName.trim(),
      role: UserRole.requester,
      office: office.trim(),
    );
    _accounts[key] = (user: newUser, password: password);
    _currentUser = newUser;
    _controller.add(_currentUser);
    return newUser;
  }

  @override
  Future<void> signOut() async {
    await _delay();
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _delay();
    final key = email.trim().toLowerCase();
    if (!_accounts.containsKey(key)) {
      throw const AuthException(
        reason: AuthFailureReason.userNotFound,
        message: AuthMessages.userNotFound,
      );
    }
  }

  @override
  Future<AppUser> updateProfile({
    required String displayName,
    required String office,
  }) async {
    await _delay();
    final current = _currentUser;
    if (current == null) {
      throw const AuthException(
        reason: AuthFailureReason.userNotFound,
        message: AuthMessages.userNotFound,
      );
    }
    final updated = current.copyWith(
      displayName: displayName.trim(),
      office: office.trim(),
    );
    final oldRecord = _accounts[current.email];
    if (oldRecord != null) {
      _accounts[current.email] = (user: updated, password: oldRecord.password);
    }
    _currentUser = updated;
    _controller.add(updated);
    return updated;
  }
}
