import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/core/navigation/go_router_refresh_stream.dart';
import 'package:rcu_movil_unsaac/core/navigation/route_error_page.dart';
import 'package:rcu_movil_unsaac/core/navigation/shell_scaffold.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/pages/profile_page.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/pages/register_page.dart';
import 'package:rcu_movil_unsaac/features/qr/presentation/pages/qr_scanner_page.dart';
import 'package:rcu_movil_unsaac/features/splash/presentation/pages/splash_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/module_placeholder_page.dart';

/// Crea la instancia declarativa de [GoRouter] con control de acceso por sesión
/// y por rol (RBAC: `requester`, `technician`, `admin`).
GoRouter createAppRouter({
  required AuthBloc authBloc,
  FirebaseStatus firebaseStatus = const FirebaseStatus.notConfigured(),
  String initialLocation = AppRoutes.splash,
}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final boardKey = GlobalKey<NavigatorState>(debugLabel: 'shellBoard');
  final reportsKey = GlobalKey<NavigatorState>(debugLabel: 'shellReports');
  final dashboardKey = GlobalKey<NavigatorState>(debugLabel: 'shellDashboard');
  final profileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authBloc.state;
      final loc = state.matchedLocation;

      final isSplash = loc == AppRoutes.splash;
      final isAuthRoute = loc == AppRoutes.login || loc == AppRoutes.register;
      final isStaffOnlyRoute =
          loc == AppRoutes.ticketsBoard || loc == AppRoutes.dashboard;

      // 1. Verificación inicial de sesión
      if (authState is AuthInitial) {
        return isSplash ? null : AppRoutes.splash;
      }

      // 2. Operación en progreso: no interrumpir formularios de login/registro
      if (authState is AuthLoading) {
        return null;
      }

      // 3. Usuario no autenticado -> siempre al login si intenta entrar a ruta protegida
      if (authState is AuthUnauthenticated) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      // 4. Usuario autenticado -> aplicar destino por rol y bloqueo RBAC
      if (authState is AuthAuthenticated) {
        final role = authState.user.role;
        final defaultHome =
            role.isStaffOrAdmin ? AppRoutes.ticketsBoard : AppRoutes.myReports;

        if (isSplash || isAuthRoute) {
          return defaultHome;
        }
        // Defensa en profundidad: un Solicitante nunca puede abrir Bandeja global ni Panel
        if (isStaffOnlyRoute && !role.isStaffOrAdmin) {
          return AppRoutes.myReports;
        }
        return null;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => LoginPage(
          showDemoShortcuts: !firebaseStatus.isReady,
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.ticketDetail,
        name: AppRoutes.ticketDetailName,
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ModulePlaceholderPage(
            title: 'Detalle de Ticket',
            subtitle: 'Seguimiento, foto ampliada, QR y línea de tiempo',
            icon: Icons.confirmation_number_outlined,
            nextBlockLabel: 'Se implementa en Bloque 5',
            ticketId: id,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.scanQr,
        name: AppRoutes.scanQrName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const QrScannerPage(),
      ),
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: rootKey,
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          // Rama 0: Bandeja técnica visual con fotos (solo Técnico y Admin)
          StatefulShellBranch(
            navigatorKey: boardKey,
            routes: [
              GoRoute(
                path: AppRoutes.ticketsBoard,
                name: AppRoutes.ticketsBoardName,
                builder: (context, state) {
                  final s = AppStrings.of(context);
                  return ModulePlaceholderPage(
                    title: s.navFeed,
                    subtitle: 'Bandeja visual de incidencias RCU con fotos',
                    icon: Icons.grid_view_rounded,
                    nextBlockLabel: 'Se implementa en Bloques 3 y 5',
                  );
                },
              ),
            ],
          ),
          // Rama 1: Mis Reportes (todos los roles)
          StatefulShellBranch(
            navigatorKey: reportsKey,
            routes: [
              GoRoute(
                path: AppRoutes.myReports,
                name: AppRoutes.myReportsName,
                builder: (context, state) {
                  final s = AppStrings.of(context);
                  return ModulePlaceholderPage(
                    title: s.navMyReports,
                    subtitle: 'Mis reportes e incidencias enviadas a la RCU',
                    icon: Icons.assignment_rounded,
                    nextBlockLabel: 'Se implementa en Bloques 3, 4 y 5',
                  );
                },
              ),
            ],
          ),
          // Rama 2: Panel Analítico fl_chart (solo Técnico y Admin)
          StatefulShellBranch(
            navigatorKey: dashboardKey,
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) {
                  final s = AppStrings.of(context);
                  return ModulePlaceholderPage(
                    title: s.navDashboard,
                    subtitle: 'Métricas RCU, gráficas fl_chart y CSV sin PII',
                    icon: Icons.bar_chart_rounded,
                    nextBlockLabel: 'Se implementa en Bloque 6',
                  );
                },
              ),
            ],
          ),
          // Rama 3: Perfil, 3 Idiomas, Tema y Cierre de Sesión (todos los roles)
          StatefulShellBranch(
            navigatorKey: profileKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) =>
                    ProfilePage(firebaseStatus: firebaseStatus),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => RouteErrorPage(error: state.error),
  );
}
