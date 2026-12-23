import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/app.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_router.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/core/navigation/route_error_page.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/my_reports_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/tickets_board_page.dart';

void main() {
  Widget buildApp({
    AppUser? initialUser,
    String initialLocation = AppRoutes.splash,
  }) {
    final repo = InMemoryAuthRepository(
      latency: Duration.zero,
      initialUser: initialUser,
    );
    final ticketRepo = InMemoryTicketRepository(latency: Duration.zero);
    final authBloc = AuthBloc(repository: repo)..add(const AuthStarted());
    final router = createAppRouter(
      authBloc: authBloc,
      initialLocation: initialLocation,
    );

    return RcuMovilApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: repo,
      ticketRepository: ticketRepo,
      authBloc: authBloc,
      router: router,
    );
  }

  group('Bloque 2 — Control de acceso RBAC en GoRouter y 3 Idiomas en vivo', () {
    testWidgets('1. Usuario sin sesión es redirigido a /login al intentar abrir /dashboard', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp(initialLocation: AppRoutes.dashboard));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar sesión'), findsWidgets);
      expect(find.text('ODS 9 · Infraestructura TIC Resiliente'), findsOneWidget);
    });

    testWidgets('2. Solicitante (requester) es bloqueado de /dashboard y ve solo 2 pestañas', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          initialUser: InMemoryAuthRepository.demoRequester,
          initialLocation: AppRoutes.dashboard,
        ),
      );
      await tester.pumpAndSettle();

      // Redirigido automáticamente a /my-tickets (MyReportsPage)
      expect(find.byType(MyReportsPage), findsOneWidget);
      // Solo 2 destinos en NavigationBar (Reportes y Perfil)
      expect(find.text('Reportes'), findsWidgets);
      expect(find.text('Perfil'), findsOneWidget);
      expect(find.text('Bandeja'), findsNothing);
      expect(find.text('Panel'), findsNothing);
    });

    testWidgets('3. Técnico (technician) entra a Bandeja y ve las 4 pestañas completas', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          initialUser: InMemoryAuthRepository.demoTechnician,
          initialLocation: AppRoutes.login,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TicketsBoardPage), findsOneWidget);
      expect(find.text('Bandeja'), findsWidgets);
      expect(find.text('Reportes'), findsOneWidget);
      expect(find.text('Panel'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
    });

    testWidgets('4. Administrador cambia idioma en vivo ES -> QU -> EN y cierra sesión', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildApp(
          initialUser: InMemoryAuthRepository.demoAdmin,
          initialLocation: AppRoutes.profile,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Perfil y Ajustes'), findsOneWidget);
      expect(find.text('Administrador RCU'), findsOneWidget);

      // Cambiar a Quechua cusqueño
      await tester.tap(find.text('QU'));
      await tester.pumpAndSettle();
      expect(find.text('Riqsichiy hinaspa Allichay'), findsOneWidget);
      expect(find.text('RCU Kamachiq'), findsOneWidget);

      // Cambiar a Inglés
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Settings'), findsOneWidget);
      expect(find.text('RCU Administrator'), findsOneWidget);

      // Cerrar sesión -> redirige reactivamente a Login en inglés
      await tester.scrollUntilVisible(
        find.text('Sign out'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsWidgets);
    });

    testWidgets('5. Ruta inexistente renderiza RouteErrorPage', (tester) async {
      await tester.pumpWidget(
        buildApp(
          initialUser: InMemoryAuthRepository.demoTechnician,
          initialLocation: '/ruta-inexistente-xyz',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RouteErrorPage), findsOneWidget);
      expect(find.text('Ruta no encontrada'), findsOneWidget);
    });
  });
}
