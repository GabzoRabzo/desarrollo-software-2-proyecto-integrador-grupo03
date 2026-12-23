import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/entities/metrics_data.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_badges.dart';

/// Gráfica circular (`PieChart`) de distribución por área técnica RCU.
///
/// Envuelta en [RepaintBoundary] para aislar el repintado del lienzo vectorial
/// respecto al scroll del resto del dashboard (Guía 08).
class AreaPieChartCard extends StatelessWidget {
  const AreaPieChartCard({super.key, required this.slices});

  final List<AreaSlice> slices;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return _ChartCardShell(
      title: s.chartByAreaTitle,
      icon: Icons.pie_chart_outline_rounded,
      child: slices.isEmpty
          ? const _EmptyChartPlaceholder()
          : Column(
              children: [
                RepaintBoundary(
                  child: SizedBox(
                    height: 190,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 36,
                        sections: [
                          for (final slice in slices)
                            PieChartSectionData(
                              value: slice.count.toDouble(),
                              color: TicketVisuals.areaAccent(
                                slice.area,
                                scheme,
                              ),
                              radius: 52,
                              title: '${slice.percentage.round()}%',
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (final slice in slices)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: TicketVisuals.areaAccent(
                                slice.area,
                                scheme,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${s.areaLabel(slice.area.name)} (${slice.count})',
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Gráfica de barras (`BarChart`) comparando tickets creados vs. atendidos por mes.
class MonthlyBarChartCard extends StatelessWidget {
  const MonthlyBarChartCard({super.key, required this.series});

  final List<MonthlyTicketsPoint> series;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final createdColor = scheme.primary;
    const closedColor = Color(0xFF047857);

    final maxVal = series.fold<int>(
      1,
      (prev, item) => math.max(prev, math.max(item.createdCount, item.closedCount)),
    );
    final maxY = (maxVal + 1).toDouble();

    return _ChartCardShell(
      title: s.chartMonthlyTitle,
      icon: Icons.bar_chart_rounded,
      child: series.isEmpty
          ? const _EmptyChartPlaceholder()
          : Column(
              children: [
                Row(
                  children: [
                    _LegendDot(color: createdColor, label: s.chartCreatedSeries),
                    const SizedBox(width: 16),
                    _LegendDot(color: closedColor, label: s.chartClosedSeries),
                  ],
                ),
                const SizedBox(height: 12),
                RepaintBoundary(
                  child: SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        maxY: maxY,
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: math.max(1, (maxY / 4).ceilToDouble()),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= series.length) {
                                  return const SizedBox.shrink();
                                }
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(
                                    series[idx].label,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0; i < series.length; i++)
                            BarChartGroupData(
                              x: i,
                              barsSpace: 4,
                              barRods: [
                                BarChartRodData(
                                  toY: series[i].createdCount.toDouble(),
                                  color: createdColor,
                                  width: 12,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                                BarChartRodData(
                                  toY: series[i].closedCount.toDouble(),
                                  color: closedColor,
                                  width: 12,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Gráfica lineal (`LineChart`) de cierres acumulados (resiliencia TIC - ODS 9).
class CumulativeLineChartCard extends StatelessWidget {
  const CumulativeLineChartCard({super.key, required this.series});

  final List<CumulativePoint> series;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final lineColor = theme.colorScheme.secondary;

    final maxVal = series.fold<int>(
      1,
      (prev, item) => math.max(prev, item.cumulativeClosed),
    );
    final maxY = (maxVal + 1).toDouble();

    return _ChartCardShell(
      title: s.chartCumulativeTitle,
      icon: Icons.show_chart_rounded,
      child: series.isEmpty
          ? const _EmptyChartPlaceholder()
          : RepaintBoundary(
              child: SizedBox(
                height: 190,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY,
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false,
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: math.max(1, (maxY / 4).ceilToDouble()),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= series.length) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                series[idx].label,
                                style: theme.textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < series.length; i++)
                            FlSpot(
                              i.toDouble(),
                              series[i].cumulativeClosed.toDouble(),
                            ),
                        ],
                        isCurved: true,
                        preventCurveOverShooting: true,
                        color: lineColor,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: lineColor.withValues(alpha: 0.16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _ChartCardShell extends StatelessWidget {
  const _ChartCardShell({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _EmptyChartPlaceholder extends StatelessWidget {
  const _EmptyChartPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 120,
      child: Center(
        child: Text(
          'Sin datos en el rango seleccionado.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}
