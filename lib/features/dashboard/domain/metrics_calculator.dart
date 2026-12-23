import 'package:rcu_movil_unsaac/features/dashboard/domain/entities/metrics_data.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Motor puro O(n) de cálculo de KPIs y series estadísticas de la RCU (Guía 08).
///
/// No depende de Flutter ni de Firestore, lo que permite validarlo en pruebas
/// unitarias deterministas y medir su rendimiento con 1 000 y 10 000 tickets.
abstract final class MetricsCalculator {
  static const _monthNames = [
    '',
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  /// Filtra la lista de tickets según la ventana temporal y el área opcional.
  static List<Ticket> filterTickets(
    List<Ticket> tickets, {
    DashboardPeriod period = DashboardPeriod.allTime,
    ServiceArea? areaFilter,
    DateTime? referenceNow,
  }) {
    final now = referenceNow ?? DateTime.now();
    final DateTime? cutoff = switch (period) {
      DashboardPeriod.last7Days => now.subtract(const Duration(days: 7)),
      DashboardPeriod.last30Days => now.subtract(const Duration(days: 30)),
      DashboardPeriod.allTime => null,
    };

    if (cutoff == null && areaFilter == null) {
      return tickets;
    }

    return [
      for (final t in tickets)
        if ((areaFilter == null || t.area == areaFilter) &&
            (cutoff == null || !t.createdAt.isBefore(cutoff)))
          t,
    ];
  }

  /// Calcula todos los indicadores y series gráficas en una sola pasada lineal.
  static MetricsData compute(
    List<Ticket> tickets, {
    DashboardPeriod period = DashboardPeriod.allTime,
    ServiceArea? areaFilter,
    DateTime? referenceNow,
  }) {
    final scoped = filterTickets(
      tickets,
      period: period,
      areaFilter: areaFilter,
      referenceNow: referenceNow,
    );

    if (scoped.isEmpty) {
      return const MetricsData.empty();
    }

    var openCount = 0;
    var resolvedOrClosedCount = 0;
    var cancelledCount = 0;
    var attentionHoursSum = 0.0;
    var attentionSamples = 0;

    final areaCounts = <ServiceArea, int>{};
    // Clave numérica compacta (year * 100 + month) para evitar strings intermedios
    final monthlyCreated = <int, int>{};
    final monthlyClosed = <int, int>{};

    for (final t in scoped) {
      switch (t.status) {
        case TicketStatus.pending:
        case TicketStatus.assigned:
        case TicketStatus.inProgress:
          openCount++;
        case TicketStatus.resolved:
        case TicketStatus.closed:
          resolvedOrClosedCount++;
        case TicketStatus.cancelled:
          cancelledCount++;
      }

      final hours = t.attentionHours;
      if (hours != null) {
        attentionHoursSum += hours;
        attentionSamples++;
      }

      areaCounts[t.area] = (areaCounts[t.area] ?? 0) + 1;

      final createdKey = t.createdAt.year * 100 + t.createdAt.month;
      monthlyCreated[createdKey] = (monthlyCreated[createdKey] ?? 0) + 1;

      if (t.status == TicketStatus.resolved || t.status == TicketStatus.closed) {
        final end = t.closedAt ?? t.resolvedAt ?? t.updatedAt;
        final closedKey = end.year * 100 + end.month;
        monthlyClosed[closedKey] = (monthlyClosed[closedKey] ?? 0) + 1;
      }
    }

    final total = scoped.length;
    final avgHours =
        attentionSamples == 0 ? 0.0 : attentionHoursSum / attentionSamples;
    final resolutionRate = (resolvedOrClosedCount / total) * 100.0;

    // Distribución por área ordenada de mayor a menor volumen
    final byArea = areaCounts.entries
        .map(
          (e) => AreaSlice(
            area: e.key,
            count: e.value,
            percentage: (e.value / total) * 100.0,
          ),
        )
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    // Últimos 6 meses presentes en orden cronológico
    final monthKeys = <int>{...monthlyCreated.keys, ...monthlyClosed.keys}
        .toList()
      ..sort();
    final recentKeys = monthKeys.length > 6
        ? monthKeys.sublist(monthKeys.length - 6)
        : monthKeys;

    final monthlySeries = <MonthlyTicketsPoint>[];
    final cumulativeSeries = <CumulativePoint>[];
    var runningClosed = 0;

    for (final key in recentKeys) {
      final year = key ~/ 100;
      final month = key % 100;
      final label = '${_monthNames[month]} ${year % 100}';
      final created = monthlyCreated[key] ?? 0;
      final closed = monthlyClosed[key] ?? 0;
      runningClosed += closed;

      monthlySeries.add(
        MonthlyTicketsPoint(
          year: year,
          month: month,
          label: label,
          createdCount: created,
          closedCount: closed,
        ),
      );
      cumulativeSeries.add(
        CumulativePoint(label: label, cumulativeClosed: runningClosed),
      );
    }

    return MetricsData(
      totalCount: total,
      openCount: openCount,
      resolvedOrClosedCount: resolvedOrClosedCount,
      cancelledCount: cancelledCount,
      averageAttentionHours: avgHours,
      resolutionRatePercent: resolutionRate,
      byArea: byArea,
      monthlySeries: monthlySeries,
      cumulativeSeries: cumulativeSeries,
    );
  }
}
