import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Ventana temporal seleccionable en el Panel Analítico RCU.
enum DashboardPeriod {
  last7Days,
  last30Days,
  allTime,
}

/// Segmento de distribución por área técnica (alimenta `PieChart`).
class AreaSlice extends Equatable {
  const AreaSlice({
    required this.area,
    required this.count,
    required this.percentage,
  });

  final ServiceArea area;
  final int count;
  final double percentage;

  @override
  List<Object?> get props => [area, count, percentage];
}

/// Serie mensual comparativa de incidencias creadas vs. atendidas (`BarChart`).
class MonthlyTicketsPoint extends Equatable {
  const MonthlyTicketsPoint({
    required this.year,
    required this.month,
    required this.label,
    required this.createdCount,
    required this.closedCount,
  });

  final int year;
  final int month;
  final String label;
  final int createdCount;
  final int closedCount;

  @override
  List<Object?> get props => [year, month, label, createdCount, closedCount];
}

/// Punto de tendencia de cierres acumulados (`LineChart` ODS 9).
class CumulativePoint extends Equatable {
  const CumulativePoint({
    required this.label,
    required this.cumulativeClosed,
  });

  final String label;
  final int cumulativeClosed;

  @override
  List<Object?> get props => [label, cumulativeClosed];
}

/// Contenedor inmutable con todos los KPIs y series gráficas del Dashboard RCU.
class MetricsData extends Equatable {
  const MetricsData({
    required this.totalCount,
    required this.openCount,
    required this.resolvedOrClosedCount,
    required this.cancelledCount,
    required this.averageAttentionHours,
    required this.resolutionRatePercent,
    required this.byArea,
    required this.monthlySeries,
    required this.cumulativeSeries,
  });

  const MetricsData.empty()
      : totalCount = 0,
        openCount = 0,
        resolvedOrClosedCount = 0,
        cancelledCount = 0,
        averageAttentionHours = 0,
        resolutionRatePercent = 0,
        byArea = const [],
        monthlySeries = const [],
        cumulativeSeries = const [];

  final int totalCount;
  final int openCount;
  final int resolvedOrClosedCount;
  final int cancelledCount;
  final double averageAttentionHours;
  final double resolutionRatePercent;
  final List<AreaSlice> byArea;
  final List<MonthlyTicketsPoint> monthlySeries;
  final List<CumulativePoint> cumulativeSeries;

  bool get isEmpty => totalCount == 0;

  @override
  List<Object?> get props => [
        totalCount,
        openCount,
        resolvedOrClosedCount,
        cancelledCount,
        averageAttentionHours,
        resolutionRatePercent,
        byArea,
        monthlySeries,
        cumulativeSeries,
      ];
}
