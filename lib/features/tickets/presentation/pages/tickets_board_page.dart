import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_badges.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_marketplace_card.dart';

/// Bandeja técnica visual estilo Marketplace para personal Técnico y Admin RCU.
///
/// Permite buscar por código (`RCU-0001`), título o pabellón, filtrar por
/// estado y área técnica, escanear un código QR en campo o publicar un reporte.
class TicketsBoardPage extends StatefulWidget {
  const TicketsBoardPage({super.key});

  @override
  State<TicketsBoardPage> createState() => _TicketsBoardPageState();
}

class _TicketsBoardPageState extends State<TicketsBoardPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final appBarFg = theme.appBarTheme.foregroundColor ?? scheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.navFeed),
            Text(
              s.boardSubtitle,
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
          IconButton(
            tooltip: s.newReportAction,
            onPressed: () => context.push(AppRoutes.createTicket),
            icon: const Icon(Icons.add_a_photo_outlined),
          ),
        ],
      ),
      body: BlocConsumer<TicketsBloc, TicketsState>(
        listener: (context, state) {
          if (state is TicketsFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          } else if (state is TicketsReady && state.feedbackMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.feedbackMessage!)));
          }
        },
        builder: (context, state) {
          if (state is TicketsInitial || state is TicketsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final ready = switch (state) {
            TicketsReady() => state,
            TicketsFailure(:final lastReadyState) => lastReadyState,
            _ => null,
          };

          if (ready == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state is TicketsFailure ? state.message : s.emptyTicketsTitle,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final tickets = ready.visibleTickets;
          final hasFilters =
              ready.statusFilter != null ||
              ready.areaFilter != null ||
              ready.priorityFilter != null ||
              ready.searchQuery.trim().isNotEmpty;

          return Column(
            children: [
              if (ready.isSaving) const LinearProgressIndicator(minHeight: 3),
              // Buscador en tiempo real
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (q) =>
                      context.read<TicketsBloc>().add(TicketsSearchChanged(q)),
                  decoration: InputDecoration(
                    hintText: s.searchTicketsHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: ready.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: s.clearFilters,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              context.read<TicketsBloc>().add(
                                const TicketsSearchChanged(''),
                              );
                            },
                          )
                        : null,
                  ),
                ),
              ),
              // Filtros rápidos por estado
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(s.filterAll),
                        selected: ready.statusFilter == null,
                        onSelected: (_) => context.read<TicketsBloc>().add(
                          const TicketsFiltersChanged(clearStatus: true),
                        ),
                      ),
                    ),
                    for (final st in TicketStatus.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(
                            TicketVisuals.statusIcon(st),
                            size: 16,
                            color: TicketVisuals.statusColor(st, scheme),
                          ),
                          label: Text(s.statusLabel(st.name)),
                          selected: ready.statusFilter == st,
                          onSelected: (selected) =>
                              context.read<TicketsBloc>().add(
                                TicketsFiltersChanged(
                                  statusFilter: selected ? st : null,
                                  clearStatus: !selected,
                                ),
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              // Filtros rápidos por área técnica RCU
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final area in ServiceArea.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(TicketVisuals.areaIcon(area), size: 15),
                          label: Text(s.areaLabel(area.name)),
                          selected: ready.areaFilter == area,
                          onSelected: (selected) =>
                              context.read<TicketsBloc>().add(
                                TicketsFiltersChanged(
                                  areaFilter: selected ? area : null,
                                  clearArea: !selected,
                                ),
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              // Contador y botón de limpieza
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${tickets.length} / ${ready.tickets.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (hasFilters)
                      TextButton.icon(
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<TicketsBloc>()
                            ..add(const TicketsSearchChanged(''))
                            ..add(
                              const TicketsFiltersChanged(
                                clearStatus: true,
                                clearArea: true,
                                clearPriority: true,
                              ),
                            );
                        },
                        icon: const Icon(
                          Icons.filter_alt_off_outlined,
                          size: 18,
                        ),
                        label: Text(s.clearFilters),
                      ),
                  ],
                ),
              ),
              // Cuadrícula / Lista responsiva de tarjetas tipo Marketplace
              Expanded(
                child: tickets.isEmpty
                    ? _EmptyBoardState(
                        title: s.emptyTicketsTitle,
                        body: s.emptyTicketsBody,
                        actionLabel: s.newReportAction,
                        onAction: () => context.push(AppRoutes.createTicket),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 720;
                          if (isWide) {
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 1.05,
                                  ),
                              itemCount: tickets.length,
                              itemBuilder: (context, index) {
                                final ticket = tickets[index];
                                return TicketMarketplaceCard(
                                  ticket: ticket,
                                  onTap: () =>
                                      context.push('/ticket/${ticket.id}'),
                                );
                              },
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: tickets.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final ticket = tickets[index];
                              return TicketMarketplaceCard(
                                ticket: ticket,
                                onTap: () =>
                                    context.push('/ticket/${ticket.id}'),
                              );
                            },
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

class _EmptyBoardState extends StatelessWidget {
  const _EmptyBoardState({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 56,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onAction,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
