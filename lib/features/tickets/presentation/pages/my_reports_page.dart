import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/core/widgets/ods_institutional_banner.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_marketplace_card.dart';

/// Pantalla «Mis Reportes» accesible para los 3 roles (`requester`, `technician`, `admin`).
///
/// - Para **Solicitantes**, muestra todas las incidencias enviadas por su cuenta
///   y un botón destacado para reportar un nuevo incidente con foto.
/// - Para **Técnicos y Administradores**, agrega un selector rápido entre
///   *Mis reportes* y *Asignados a mí*.
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key});

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  bool _showAssignedToMe = false;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final authState = context.watch<AuthBloc>().state;
    final currentUser =
        authState is AuthAuthenticated ? authState.user : null;
    final isStaff = currentUser?.role.isStaffOrAdmin ?? false;

    final appBarFg = theme.appBarTheme.foregroundColor ?? scheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.navMyReports),
            Text(
              s.myReportsSubtitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: appBarFg.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.scanQrTooltip,
            onPressed: () => context.push(AppRoutes.scanQr),
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createTicket),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text(s.newReportAction),
      ),
      body: BlocBuilder<TicketsBloc, TicketsState>(
        builder: (context, state) {
          if (state is TicketsInitial || state is TicketsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final ready = switch (state) {
            TicketsReady() => state,
            TicketsFailure(:final lastReadyState) => lastReadyState,
            _ => null,
          };

          final allTickets = ready?.tickets ?? const <Ticket>[];
          final uid = currentUser?.uid;

          final scopedTickets = allTickets.where((t) {
            if (uid == null) return true;
            if (isStaff && _showAssignedToMe) {
              return t.assignedTechnicianId == uid;
            }
            return t.requesterId == uid;
          }).toList();

          final pendingCount = scopedTickets
              .where((t) => t.status == TicketStatus.pending)
              .length;
          final activeCount = scopedTickets
              .where(
                (t) =>
                    t.status == TicketStatus.assigned ||
                    t.status == TicketStatus.inProgress,
              )
              .length;
          final doneCount = scopedTickets
              .where(
                (t) =>
                    t.status == TicketStatus.resolved ||
                    t.status == TicketStatus.closed,
              )
              .length;

          return Column(
            children: [
              if (ready?.isSaving == true)
                const LinearProgressIndicator(minHeight: 3),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: OdsInstitutionalBanner(subtitle: s.myReportsSubtitle),
              ),
              // Resumen compacto de estados del usuario
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _MiniStatCard(
                        label: s.statusLabel('pending'),
                        value: '$pendingCount',
                        color: const Color(0xFFB45309),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniStatCard(
                        label: s.statusLabel('inProgress'),
                        value: '$activeCount',
                        color: const Color(0xFF1D4ED8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniStatCard(
                        label: s.statusLabel('closed'),
                        value: '$doneCount',
                        color: const Color(0xFF047857),
                      ),
                    ),
                  ],
                ),
              ),
              if (isStaff)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment<bool>(
                        value: false,
                        icon: const Icon(Icons.outbox_outlined),
                        label: Text(s.tabMyCreated),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: const Icon(Icons.engineering_outlined),
                        label: Text(s.tabAssignedToMe),
                      ),
                    ],
                    selected: {_showAssignedToMe},
                    onSelectionChanged: (sel) {
                      setState(() => _showAssignedToMe = sel.first);
                    },
                  ),
                ),
              Expanded(
                child: scopedTickets.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.assignment_outlined,
                                size: 54,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                s.emptyTicketsTitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                s.emptyTicketsBody,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                        itemCount: scopedTickets.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final ticket = scopedTickets[index];
                          return TicketMarketplaceCard(
                            ticket: ticket,
                            onTap: () => context.push('/ticket/${ticket.id}'),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
