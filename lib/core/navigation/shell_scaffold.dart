import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';

/// Marco persistente con barra de navegación inferior adaptada al rol (RBAC).
///
/// - **Solicitante (`requester`):** ve únicamente `[Reportes | Perfil]`.
/// - **Técnico (`technician`) y Administrador (`admin`):** ven las 4 pestañas
///   `[Bandeja | Reportes | Panel | Perfil]`.
///
/// Las ramas internas del `StatefulShellRoute` conservan siempre los índices
/// fijos `0: Bandeja`, `1: Reportes`, `2: Panel`, `3: Perfil`.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final authState = context.watch<AuthBloc>().state;
    final role = authState is AuthAuthenticated
        ? authState.user.role
        : UserRole.requester;

    // Lista de destinos visibles y su índice de rama correspondiente en GoRouter.
    final items = <({int branchIndex, NavigationDestination destination})>[
      if (role.isStaffOrAdmin)
        (
          branchIndex: 0,
          destination: NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: s.navFeed,
          ),
        ),
      (
        branchIndex: 1,
        destination: NavigationDestination(
          icon: const Icon(Icons.assignment_outlined),
          selectedIcon: const Icon(Icons.assignment_rounded),
          label: s.navMyReports,
        ),
      ),
      if (role.isStaffOrAdmin)
        (
          branchIndex: 2,
          destination: NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: s.navDashboard,
          ),
        ),
      (
        branchIndex: 3,
        destination: NavigationDestination(
          icon: const Icon(Icons.person_outline_rounded),
          selectedIcon: const Icon(Icons.person_rounded),
          label: s.navProfile,
        ),
      ),
    ];

    final selectedVisibleIndex = items.indexWhere(
      (item) => item.branchIndex == navigationShell.currentIndex,
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedVisibleIndex >= 0 ? selectedVisibleIndex : 0,
        onDestinationSelected: (visibleIndex) {
          final targetBranch = items[visibleIndex].branchIndex;
          navigationShell.goBranch(
            targetBranch,
            initialLocation: targetBranch == navigationShell.currentIndex,
          );
        },
        destinations: [for (final item in items) item.destination],
      ),
    );
  }
}
