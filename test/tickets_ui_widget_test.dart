import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/app.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_router.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/qr/presentation/widgets/ticket_qr_card.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/create_ticket_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/ticket_detail_page.dart';

void main() {
  Widget buildApp({
    required AppUser user,
    required String initialLocation,
    InMemoryTicketRepository? ticketRepository,
  }) {
    final authRepo = InMemoryAuthRepository(
      latency: Duration.zero,
      initialUser: user,
    );
    final tRepo =
        ticketRepository ?? InMemoryTicketRepository(latency: Duration.zero);
    final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());
    final router = createAppRouter(
      authBloc: authBloc,
      initialLocation: initialLocation,
    );

    return RcuMovilApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: authRepo,
      ticketRepository: tRepo,
      authBloc: authBloc,
      router: router,
    );
  }

  group('Bloque 5 — UI Marketplace, Creación y Detalle con Reglas RCU', () {
    testWidgets('1. Bandeja técnica filtra incidencias en vivo por búsqueda', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          user: InMemoryAuthRepository.demoTechnician,
          initialLocation: AppRoutes.ticketsBoard,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('6 / 6'), findsOneWidget);
      expect(find.text('RCU-0001'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Biblioteca');
      await tester.pumpAndSettle();

      expect(find.text('1 / 6'), findsOneWidget);
      expect(find.text('RCU-0005'), findsOneWidget);
      expect(find.text('RCU-0001'), findsNothing);
    });

    testWidgets('2. Solicitante crea un nuevo reporte validado desde MyReportsPage', (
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
          user: InMemoryAuthRepository.demoRequester,
          initialLocation: AppRoutes.myReports,
        ),
      );
      await tester.pumpAndSettle();

      // Abrir formulario desde FAB
      await tester.tap(find.text('Nuevo reporte'));
      await tester.pumpAndSettle();
      expect(find.byType(CreateTicketPage), findsOneWidget);

      // Llenar título, ubicación y descripción válidos
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Router apagado en Lab 101');
      await tester.enterText(fields.at(1), 'Pabellón IN - Lab 101');
      await tester.enterText(
        fields.at(2),
        'El router principal no enciende desde las 8:00 AM y no hay red.',
      );

      await tester.scrollUntilVisible(
        find.text('Publicar incidencia'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Publicar incidencia'));
      await tester.pumpAndSettle();

      // Al volver a Mis Reportes, el ticket nuevo aparece en pantalla
      expect(find.text('Router apagado en Lab 101'), findsOneWidget);
    });

    testWidgets(
      '3. Detalle muestra QR, auditoría y permite al técnico autoasignarse tkt-001',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          buildApp(
            user: InMemoryAuthRepository.demoTechnician,
            initialLocation: '/ticket/tkt-001',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TicketDetailPage), findsOneWidget);
        expect(find.text('RCU-0001'), findsWidgets);
        expect(find.byType(TicketQrCard), findsOneWidget);

        // Autoasignarse ticket pendiente
        await tester.scrollUntilVisible(
          find.text('Tomar ticket (Autoasignarme)'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Tomar ticket (Autoasignarme)'));
        await tester.pumpAndSettle();

        // Ahora debe ofrecer «Iniciar atención» en estado Asignado
        expect(find.text('Iniciar atención'), findsOneWidget);
      },
    );

    testWidgets(
      '4. Admin ve bloqueo de prioridad en ticket ya asignado y exige solución al cerrar',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // tkt-004 está resuelto (hasBeenAssigned == true)
        await tester.pumpWidget(
          buildApp(
            user: InMemoryAuthRepository.demoAdmin,
            initialLocation: '/ticket/tkt-004',
          ),
        );
        await tester.pumpAndSettle();

        // Debe mostrar aviso explícito de prioridad bloqueada
        expect(
          find.textContaining('Prioridad bloqueada'),
          findsOneWidget,
        );

        // Abrir diálogo de cierre
        await tester.tap(find.text('Cerrar ticket'));
        await tester.pumpAndSettle();

        final dialogCloseBtn = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Cerrar ticket'),
        );

        // Vaciar la solución -> debe bloquear el cierre (regla RCU)
        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
          'ok',
        );
        await tester.tap(dialogCloseBtn);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('al menos 5 caracteres'),
          findsOneWidget,
        );

        // Ingresar solución técnica válida y confirmar cierre
        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
          'Mantenimiento completado y equipo probado correctamente.',
        );
        await tester.tap(dialogCloseBtn);
        await tester.pumpAndSettle();

        // Ahora el ticket pasa a estado terminal inmutable
        expect(find.textContaining('Estado terminal inmutable'), findsOneWidget);
      },
    );
  });
}
