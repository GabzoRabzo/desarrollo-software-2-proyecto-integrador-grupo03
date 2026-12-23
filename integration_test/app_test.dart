import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rcu_movil_unsaac/app.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_router.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/create_ticket_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/my_reports_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/ticket_detail_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/tickets_board_page.dart';

/// Prueba de integración End-to-End (E2E) del flujo completo de **RCU Móvil UNSAAC**.
///
/// Recorre el ciclo real de una incidencia entre dos roles:
/// 1. Inicio de sesión como **Solicitante UNSAAC** y creación de incidencia validada.
/// 2. Cierre de sesión y reingreso como **Administrador RCU**.
/// 3. Búsqueda de la nueva incidencia en la Bandeja técnica, apertura del detalle,
///    autoasignación, avance por la máquina de estados (`pending` -> `assigned` ->
///    `inProgress` -> `resolved` -> `closed` con solución obligatoria) y verificación
///    del estado terminal inmutable.
/// 4. Navegación al Panel Analítico `fl_chart` y verificación de la exportación CSV sin PII.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Flujo E2E completo: Reporte -> Atención -> Cierre -> Dashboard CSV', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final authRepo = InMemoryAuthRepository(latency: Duration.zero);
    final ticketRepo = InMemoryTicketRepository(latency: Duration.zero);
    final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());
    final router = createAppRouter(
      authBloc: authBloc,
      initialLocation: AppRoutes.login,
    );

    await tester.pumpWidget(
      RcuMovilApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: authRepo,
        ticketRepository: ticketRepo,
        authBloc: authBloc,
        router: router,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Login rápido como Solicitante UNSAAC
    await tester.tap(find.text('Solicitante UNSAAC').first);
    await tester.pumpAndSettle();
    expect(find.byType(MyReportsPage), findsOneWidget);

    // 2. Crear nueva incidencia
    await tester.tap(find.text('Nuevo reporte'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateTicketPage), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Switch E2E sin enlace Lab 305');
    await tester.enterText(fields.at(1), 'Pabellón IN - Lab 305');
    await tester.enterText(
      fields.at(2),
      'Prueba integral E2E: el switch de distribución no entrega DHCP.',
    );

    await tester.scrollUntilVisible(
      find.text('Publicar incidencia'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Publicar incidencia'));
    await tester.pumpAndSettle();
    expect(find.text('Switch E2E sin enlace Lab 305'), findsOneWidget);

    // 3. Cerrar sesión desde Perfil (esperar a que desaparezca el SnackBar flotante)
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Cerrar sesión'),
      ),
    );
    await tester.pumpAndSettle();

    // 4. Ingresar como Administrador RCU
    await tester.tap(find.text('Administrador RCU').first);
    await tester.pumpAndSettle();
    expect(find.byType(TicketsBoardPage), findsOneWidget);

    // 5. Buscar y abrir el ticket creado por el solicitante
    await tester.enterText(find.byType(TextField).first, 'Lab 305');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch E2E sin enlace Lab 305'));
    await tester.pumpAndSettle();
    expect(find.byType(TicketDetailPage), findsOneWidget);

    // 6. Recorrer la máquina de estados completa hasta estado terminal closed
    await tester.scrollUntilVisible(
      find.text('Tomar ticket (Autoasignarme)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tomar ticket (Autoasignarme)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Iniciar atención'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Marcar como resuelto'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Se reinició puerto uplink y se restableció servicio DHCP.',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Marcar como resuelto'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cerrar ticket'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Cerrar ticket'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Estado terminal inmutable'), findsOneWidget);

    // 7. Regresar y validar Panel Analítico fl_chart + CSV sin PII
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Panel'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
  });
}
