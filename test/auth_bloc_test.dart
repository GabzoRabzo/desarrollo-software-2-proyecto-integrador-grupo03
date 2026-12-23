import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/features/auth/data/firebase_auth_error_mapper.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/auth_validators.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  const techUser = AppUser(
    uid: 'uid-tec-01',
    email: 'tecnico@unsaac.edu.pe',
    displayName: 'Jairo Rodriguez',
    role: UserRole.technician,
    office: 'Oficina RCU',
    assignedArea: 'network',
  );

  setUp(() {
    mockRepo = MockAuthRepository();
    when(() => mockRepo.authStateChanges)
        .thenAnswer((_) => const Stream.empty());
  });

  group('Bloque 2 — Roles, Validadores y Mapeador Firebase', () {
    test('UserRole.fromString asigna correctamente roles y cae en requester por seguridad', () {
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('technician'), UserRole.technician);
      expect(UserRole.fromString('staff'), UserRole.technician);
      expect(UserRole.fromString('requester'), UserRole.requester);
      expect(UserRole.fromString('desconocido'), UserRole.requester);
      expect(UserRole.fromString(null), UserRole.requester);

      expect(UserRole.requester.isStaffOrAdmin, isFalse);
      expect(UserRole.technician.isStaffOrAdmin, isTrue);
      expect(UserRole.technician.isAdmin, isFalse);
      expect(UserRole.admin.isAdmin, isTrue);
    });

    test('AuthValidators valida correo, contraseña, confirmación, nombre y oficina', () {
      const s = AppStrings(AppLanguage.es);
      expect(AuthValidators.validateEmail('', s), isNotNull);
      expect(AuthValidators.validateEmail('mal-correo', s), isNotNull);
      expect(AuthValidators.validateEmail('jairo@unsaac.edu.pe', s), isNull);

      expect(AuthValidators.validatePassword('123', s), isNotNull);
      expect(AuthValidators.validatePassword('rcu123', s), isNull);

      expect(AuthValidators.validateConfirmPassword('a', 'b', s), isNotNull);
      expect(AuthValidators.validateConfirmPassword('rcu123', 'rcu123', s), isNull);

      expect(AuthValidators.validateDisplayName('Jo', s), isNotNull);
      expect(AuthValidators.validateDisplayName('Joan Quispe', s), isNull);

      expect(AuthValidators.validateOffice('', s), isNotNull);
      expect(AuthValidators.validateOffice('Pabellón IN', s), isNull);
    });

    test('FirebaseAuthErrorMapper traduce códigos nativos a AuthException tipadas', () {
      expect(
        FirebaseAuthErrorMapper.fromCode('wrong-password').reason,
        AuthFailureReason.wrongPassword,
      );
      expect(
        FirebaseAuthErrorMapper.fromCode('email-already-in-use').reason,
        AuthFailureReason.emailAlreadyInUse,
      );
      expect(
        FirebaseAuthErrorMapper.fromCode('network-request-failed').reason,
        AuthFailureReason.networkError,
      );
      expect(
        FirebaseAuthErrorMapper.fromCode('codigo-raro').reason,
        AuthFailureReason.unknown,
      );
    });
  });

  group('Bloque 2 — AuthBloc con Mocktail', () {
    blocTest<AuthBloc, AuthState>(
      'AuthLoginRequested exitoso autentica con rol técnico y verifica llamada',
      setUp: () {
        when(
          () => mockRepo.signInWithEmailAndPassword(
            email: 'tecnico@unsaac.edu.pe',
            password: 'rcu123',
          ),
        ).thenAnswer((_) async => techUser);
      },
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(
          email: 'tecnico@unsaac.edu.pe',
          password: 'rcu123',
        ),
      ),
      expect: () => const [
        AuthLoading(),
        AuthAuthenticated(user: techUser),
      ],
      verify: (_) {
        verify(
          () => mockRepo.signInWithEmailAndPassword(
            email: 'tecnico@unsaac.edu.pe',
            password: 'rcu123',
          ),
        ).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'AuthLoginRequested fallido emite AuthUnauthenticated con errorMessage',
      setUp: () {
        when(
          () => mockRepo.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(
          const AuthException(
            reason: AuthFailureReason.invalidCredentials,
            message: AuthMessages.invalidCredentials,
          ),
        );
      },
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(
          email: 'x@unsaac.edu.pe',
          password: 'mal',
        ),
      ),
      expect: () => const [
        AuthLoading(),
        AuthUnauthenticated(errorMessage: AuthMessages.invalidCredentials),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthPasswordResetRequested confirma envío de recuperación',
      setUp: () {
        when(() => mockRepo.sendPasswordResetEmail('tecnico@unsaac.edu.pe'))
            .thenAnswer((_) async {});
      },
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested('tecnico@unsaac.edu.pe'),
      ),
      expect: () => const [
        AuthLoading(),
        AuthUnauthenticated(
          infoMessage: 'Se envió un enlace de recuperación a tu correo.',
        ),
      ],
      verify: (_) {
        verify(() => mockRepo.sendPasswordResetEmail('tecnico@unsaac.edu.pe'))
            .called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'AuthLogoutRequested cierra sesión y emite AuthUnauthenticated',
      setUp: () {
        when(() => mockRepo.signOut()).thenAnswer((_) async {});
      },
      seed: () => const AuthAuthenticated(user: techUser),
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => const [AuthUnauthenticated()],
      verify: (_) => verify(() => mockRepo.signOut()).called(1),
    );
  });
}
