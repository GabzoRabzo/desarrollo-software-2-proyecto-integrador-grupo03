import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/widgets/ods_institutional_banner.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/entities/metrics_data.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/metrics_calculator.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/metrics_csv_exporter.dart';
import 'package:rcu_movil_unsaac/features/dashboard/presentation/widgets/dashboard_charts.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_badges.dart';

/// Panel Analítico de la Oficina de Red de Comunicaciones UNSAAC (`/dashboard`).
///
/// Accesible exclusivamente para personal Técnico y Administrador (RBAC).
/// Presenta 4 KPIs operativos, filtros interactivos por periodo y área, tres
/// visualizaciones `fl_chart` aisladas con [RepaintBoundary] y exportación CSV
/// estrictamente anonimizada (sin PII).
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardPeriod _period = DashboardPeriod.allTime;
  ServiceArea? _areaFilter;

  Future<void> _showCsvExportDialog(
    BuildContext context,
    List<Ticket> scopedTickets,
  ) async {
    final s = AppStrings.read(context);
    final csv = MetricsCsvExporter.exportWithoutPii(scopedTickets);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.csvPreviewTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.csvNoPiiNotice,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    csv,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.cancel),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.csvCopiedFeedback)),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(s.copyCsvAction),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<TicketsBloc, TicketsState>(
      builder: (context, state) {
        final ready = switch (state) {
          TicketsReady() => state,
          TicketsFailure(:final lastReadyState) => lastReadyState,
          _ => null,
        };
        final allTickets = ready?.tickets ?? const <Ticket>[];
        final scopedTickets = MetricsCalculator.filterTickets(
          allTickets,
          period: _period,
          areaFilter: _areaFilter,
        );
        final metrics = MetricsCalculator.compute(
          allTickets,
          period: _period,
          areaFilter: _areaFilter,
        );

        final appBarFg =
            theme.appBarTheme.foregroundColor ?? scheme.onPrimary;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.navDashboard),
                Text(
                  s.dashboardSubtitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: appBarFg.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: s.exportCsvAction,
                onPressed: () => _showCsvExportDialog(context, scopedTickets),
                icon: const Icon(Icons.download_outlined),
              ),
            ],
          ),
          body: state is TicketsInitial || state is TicketsLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: [
                    // Banner institucional ODS 9 (identidad visual Unidad I)
                    OdsInstitutionalBanner(subtitle: s.dashboardSubtitle),
                    const SizedBox(height: 12),
                    // Filtro de ventana temporal
                    SegmentedButton<DashboardPeriod>(
                      segments: [
                        ButtonSegment(
                          value: DashboardPeriod.last7Days,
                          label: Text(s.periodLast7Days),
                        ),
                        ButtonSegment(
                          value: DashboardPeriod.last30Days,
                          label: Text(s.periodLast30Days),
                        ),
                        ButtonSegment(
                          value: DashboardPeriod.allTime,
                          label: Text(s.periodAllTime),
                        ),
                      ],
                      selected: {_period},
                      onSelectionChanged: (sel) =>
                          setState(() => _period = sel.first),
                    ),
                    const SizedBox(height: 10),
                    // Filtro horizontal por área técnica RCU
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s.filterAll),
                              selected: _areaFilter == null,
                              onSelected: (_) =>
                                  setState(() => _areaFilter = null),
                            ),
                          ),
                          for (final area in ServiceArea.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(
                                  TicketVisuals.areaIcon(area),
                                  size: 15,
                                ),
                                label: Text(s.areaLabel(area.name)),
                                selected: _areaFilter == area,
                                onSelected: (selected) => setState(
                                  () => _areaFilter = selected ? area : null,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Cuadrícula 2x2 de KPIs principales
                    Row(
                      children: [
                        Expanded(
                          child: _KpiCard(
                            label: s.kpiTotal,
                            value: '${metrics.totalCount}',
                            icon: Icons.confirmation_number_outlined,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiCard(
                            label: s.kpiOpen,
                            value: '${metrics.openCount}',
                            icon: Icons.pending_actions_rounded,
                            color: const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _KpiCard(
                            label: s.kpiResolved,
                            value:
                                '${metrics.resolvedOrClosedCount} (${metrics.resolutionRatePercent.round()}%)',
                            icon: Icons.task_alt_rounded,
                            color: const Color(0xFF047857),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiCard(
                            label: s.kpiAvgHours,
                            value: metrics.averageAttentionHours
                                .toStringAsFixed(1),
                            icon: Icons.timer_outlined,
                            color: scheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Barra de cumplimiento de resolución ODS 9 (inspirada en Unidad I)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Cumplimiento de Resolución RCU (ODS 9)',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${metrics.resolutionRatePercent.toStringAsFixed(1)}%',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: (metrics.resolutionRatePercent / 100.0)
                                    .clamp(0.0, 1.0),
                                minHeight: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 3 gráficas fl_chart aisladas en RepaintBoundary
                    AreaPieChartCard(slices: metrics.byArea),
                    const SizedBox(height: 12),
                    MonthlyBarChartCard(series: metrics.monthlySeries),
                    const SizedBox(height: 12),
                    CumulativeLineChartCard(series: metrics.cumulativeSeries),
                  ],
                ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
