import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/entities/metrics_data.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/metrics_calculator.dart';
import 'package:rcu_movil_unsaac/features/dashboard/domain/metrics_csv_exporter.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

void main() {
  final now = DateTime(2026, 12, 23, 15, 0);

  Ticket sampleTicket({
    required String id,
    required String code,
    required ServiceArea area,
    required TicketStatus status,
    required DateTime createdAt,
    DateTime? resolvedAt,
    DateTime? closedAt,
    String location = 'Pabellón IN, Aula 304',
  }) {
    return Ticket(
      id: id,
      code: code,
      title: 'Incidencia $code',
      description: 'Descripción técnica de prueba para $code',
      area: area,
      location: location,
      status: status,
      priority: TicketPriority.normal,
      requesterId: 'uid-secreto-999',
      requesterName: 'Juan Pérez Confidencial',
      assignedTechnicianId: 'tech-secreto-777',
      assignedTechnicianName: 'Técnico Confidencial',
      createdAt: createdAt,
      updatedAt: closedAt ?? resolvedAt ?? createdAt,
      resolvedAt: resolvedAt,
      closedAt: closedAt,
    );
  }

  group('Bloque 6 — MetricsCalculator (KPIs, filtros y series)', () {
    test('calcula KPIs, tasa de resolución, promedio de horas y series por mes', () {
      final tickets = [
        sampleTicket(
          id: '1',
          code: 'RCU-0001',
          area: ServiceArea.network,
          status: TicketStatus.pending,
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        sampleTicket(
          id: '2',
          code: 'RCU-0002',
          area: ServiceArea.network,
          status: TicketStatus.closed,
          createdAt: now.subtract(const Duration(days: 2, hours: 4)),
          resolvedAt: now.subtract(const Duration(days: 2)),
          closedAt: now.subtract(const Duration(days: 2)),
        ),
        sampleTicket(
          id: '3',
          code: 'RCU-0003',
          area: ServiceArea.cabling,
          status: TicketStatus.resolved,
          createdAt: now.subtract(const Duration(days: 40, hours: 8)),
          resolvedAt: now.subtract(const Duration(days: 40)),
        ),
        sampleTicket(
          id: '4',
          code: 'RCU-0004',
          area: ServiceArea.hardware,
          status: TicketStatus.cancelled,
          createdAt: now.subtract(const Duration(days: 5)),
        ),
      ];

      final all = MetricsCalculator.compute(tickets, referenceNow: now);
      expect(all.totalCount, 4);
      expect(all.openCount, 1);
      expect(all.resolvedOrClosedCount, 2);
      expect(all.cancelledCount, 1);
      expect(all.resolutionRatePercent, closeTo(50.0, 0.01));
      // Ticket 2 tardó 4h y Ticket 3 tardó 8h => promedio 6.0h
      expect(all.averageAttentionHours, closeTo(6.0, 0.01));
      expect(all.byArea.first.area, ServiceArea.network);
      expect(all.byArea.first.count, 2);
      expect(all.cumulativeSeries.last.cumulativeClosed, 2);

      // Filtro últimos 7 días excluye el ticket de hace 40 días
      final last7 = MetricsCalculator.compute(
        tickets,
        period: DashboardPeriod.last7Days,
        referenceNow: now,
      );
      expect(last7.totalCount, 3);
      expect(last7.resolvedOrClosedCount, 1);

      // Filtro por área cabling devuelve solo 1 ticket
      final onlyCabling = MetricsCalculator.compute(
        tickets,
        areaFilter: ServiceArea.cabling,
        referenceNow: now,
      );
      expect(onlyCabling.totalCount, 1);
      expect(onlyCabling.byArea.single.area, ServiceArea.cabling);
    });

    test('retorna MetricsData.empty() cuando no hay tickets en el rango', () {
      final empty = MetricsCalculator.compute(const []);
      expect(empty.isEmpty, isTrue);
      expect(empty.totalCount, 0);
      expect(empty.averageAttentionHours, 0);
      expect(empty.byArea, isEmpty);
    });
  });

  group('Bloque 6 — MetricsCsvExporter (Privacidad sin PII)', () {
    test('exporta columnas operativas, escapa comas y omite toda PII', () {
      final ticket = sampleTicket(
        id: '1',
        code: 'RCU-0099',
        area: ServiceArea.software,
        status: TicketStatus.closed,
        createdAt: DateTime.utc(2026, 12, 20, 10, 0),
        resolvedAt: DateTime.utc(2026, 12, 20, 12, 30),
        location: 'Pabellón IN, Aula 304',
      );

      final csv = MetricsCsvExporter.exportWithoutPii([ticket]);
      expect(csv, contains(MetricsCsvExporter.header));
      expect(csv, contains('RCU-0099,software,closed,normal,"Pabellón IN, Aula 304"'));
      expect(csv, contains('2.50'));

      // Verificación estricta de privacidad: ningún dato personal puede filtrarse
      expect(csv, isNot(contains('uid-secreto-999')));
      expect(csv, isNot(contains('Juan Pérez')));
      expect(csv, isNot(contains('tech-secreto-777')));
      expect(csv, isNot(contains('Técnico Confidencial')));
    });
  });

  group('Bloque 6 — Benchmark de rendimiento O(n) (1 000 y 10 000 tickets)', () {
    List<Ticket> generateSynthetic(int count) {
      const areas = ServiceArea.values;
      const statuses = TicketStatus.values;
      return List.generate(count, (i) {
        final created = now.subtract(Duration(hours: (i % 180) * 12 + 2));
        final status = statuses[i % statuses.length];
        final done =
            status == TicketStatus.resolved || status == TicketStatus.closed;
        return sampleTicket(
          id: 'bench-$i',
          code: 'RCU-${i.toString().padLeft(5, '0')}',
          area: areas[i % areas.length],
          status: status,
          createdAt: created,
          resolvedAt: done ? created.add(const Duration(hours: 3)) : null,
          closedAt:
              status == TicketStatus.closed ? created.add(const Duration(hours: 4)) : null,
        );
      });
    }

    test('procesa 1 000 tickets por debajo del presupuesto (< 50 ms)', () {
      final dataset = generateSynthetic(1000);
      final sw = Stopwatch()..start();
      final result = MetricsCalculator.compute(dataset, referenceNow: now);
      sw.stop();

      expect(result.totalCount, 1000);
      expect(sw.elapsedMilliseconds, lessThan(50));
    });

    test('procesa 10 000 tickets en tiempo lineal (< 250 ms)', () {
      final dataset = generateSynthetic(10000);
      final sw = Stopwatch()..start();
      final result = MetricsCalculator.compute(dataset, referenceNow: now);
      sw.stop();

      expect(result.totalCount, 10000);
      expect(sw.elapsedMilliseconds, lessThan(250));
    });
  });
}
