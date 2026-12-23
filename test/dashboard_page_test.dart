import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/app.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_router.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';

void main() {
  Widget buildDashboardApp() {
    final authRepo = InMemoryAuthRepository(
      latency: Duration.zero,
      initialUser: InMemoryAuthRepository.demoAdmin,
    );
    final ticketRepo = InMemoryTicketRepository(latency: Duration.zero);
    final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());
    final router = createAppRouter(
      authBloc: authBloc,
      initialLocation: AppRoutes.dashboard,
    );

    return RcuMovilApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: authRepo,
      ticketRepository: ticketRepo,
      authBloc: authBloc,
      router: router,
    );
  }

  group('Bloque 6 — DashboardPage con fl_chart, filtros y CSV sin PII', () {
    testWidgets(
      'renderiza KPIs, las 3 gráficas fl_chart y permite filtrar por área y abrir CSV',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildDashboardApp());
        await tester.pumpAndSettle();

        expect(find.byType(DashboardPage), findsOneWidget);
        expect(find.text('Total tickets'), findsOneWidget);
        expect(find.text('6'), findsWidgets);
        expect(find.byType(PieChart), findsOneWidget);
        expect(find.byType(BarChart), findsOneWidget);
        expect(find.byType(LineChart), findsOneWidget);

        // Filtrar por área «Switch y Cableado» -> desplazar chip a vista y verificar KPI = 2
        final cablingChip = find.widgetWithText(ChoiceChip, 'Switch y Cableado');
        await tester.ensureVisible(cablingChip);
        await tester.pumpAndSettle();
        await tester.tap(cablingChip);
        await tester.pumpAndSettle();
        expect(find.text('2'), findsWidgets);

        // Abrir vista previa de exportación CSV sin PII
        await tester.tap(find.byIcon(Icons.download_outlined));
        await tester.pumpAndSettle();
        expect(
          find.text('Exportación CSV sin datos personales (sin PII)'),
          findsOneWidget,
        );
        expect(
          find.textContaining('code,area,status,priority,location'),
          findsOneWidget,
        );
      },
    );
  });
}
