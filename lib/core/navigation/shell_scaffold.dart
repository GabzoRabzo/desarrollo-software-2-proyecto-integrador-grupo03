import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';

/// Marco persistente responsivo inspirado en el `AppShell` de la Unidad I.
///
/// - **Web / Escritorio / Tablet (`>= 900 dp`):** muestra la barra lateral
///   institucional con gradiente Granate UNSAAC, escudo oficial, perfil activo
///   y menú con acento dorado heráldico (`#C9A227`).
/// - **Móvil (`< 900 dp`):** barra de navegación inferior blanca con indicador
///   dorado suave (`#F7EDCB`) adaptada al rol (RBAC):
///   - **Solicitante (`requester`):** `[Reportes | Perfil]`.
///   - **Técnico / Admin:** `[Bandeja | Reportes | Panel | Perfil]`.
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
    final user = authState is AuthAuthenticated ? authState.user : null;
    final role = user?.role ?? UserRole.requester;

    final items = <({
      int branchIndex,
      IconData icon,
      IconData selectedIcon,
      String label,
    })>[
      if (role.isStaffOrAdmin)
        (
          branchIndex: 0,
          icon: Icons.grid_view_outlined,
          selectedIcon: Icons.grid_view_rounded,
          label: s.navFeed,
        ),
      (
        branchIndex: 1,
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment_rounded,
        label: s.navMyReports,
      ),
      if (role.isStaffOrAdmin)
        (
          branchIndex: 2,
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart_rounded,
          label: s.navDashboard,
        ),
      (
        branchIndex: 3,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: s.navProfile,
      ),
    ];

    final selectedVisibleIndex = items.indexWhere(
      (item) => item.branchIndex == navigationShell.currentIndex,
    );

    void onSelect(int visibleIndex) {
      final targetBranch = items[visibleIndex].branchIndex;
      navigationShell.goBranch(
        targetBranch,
        initialLocation: targetBranch == navigationShell.currentIndex,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                _InstitutionalSidebar(
                  user: user,
                  items: items,
                  selectedIndex:
                      selectedVisibleIndex >= 0 ? selectedVisibleIndex : 0,
                  onSelect: onSelect,
                ),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedVisibleIndex >= 0 ? selectedVisibleIndex : 0,
            onDestinationSelected: onSelect,
            destinations: [
              for (final item in items)
                NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(
                    item.selectedIcon,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  label: item.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _InstitutionalSidebar extends StatelessWidget {
  const _InstitutionalSidebar({
    required this.user,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final AppUser? user;
  final List<({
    int branchIndex,
    IconData icon,
    IconData selectedIcon,
    String label,
  })> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Container(
      width: 254,
      decoration: const BoxDecoration(gradient: AppTheme.sidebarGradient),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cabecera institucional con escudo oficial UNSAAC
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      'assets/images/logounsaac_hd.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.school_rounded,
                        color: AppTheme.defaultSeed,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RCU Móvil',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'UNSAAC · ODS 9',
                          style: TextStyle(
                            color: AppTheme.heraldicGold,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (user != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.heraldicGold.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user!.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.roleLabel(user!.role.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFF2D98B),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            // Enlaces de navegación con barra lateral dorada activa
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  final selected = i == selectedIndex;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onSelect(i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: selected
                              ? BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: const Border(
                                    left: BorderSide(
                                      color: AppTheme.heraldicGold,
                                      width: 4,
                                    ),
                                  ),
                                )
                              : null,
                          child: Row(
                            children: [
                              Icon(
                                selected ? item.selectedIcon : item.icon,
                                color: selected
                                    ? AppTheme.heraldicGold
                                    : Colors.white.withValues(alpha: 0.85),
                                size: 21,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'UNSAAC · FIEEIM · EPIIS\nGrupo 03 · 2026-II',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
