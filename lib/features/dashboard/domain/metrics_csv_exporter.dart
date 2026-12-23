import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Exportador CSV institucional **estrictamente sin datos personales (sin PII)**.
///
/// Omite intencionalmente `requesterId`, `requesterName`, correos electrónicos
/// y nombres de técnicos para que el reporte pueda compartirse con autoridades
/// de la UNSAAC o usarse en informes ODS 9 cumpliendo buenas prácticas de
/// privacidad (Guía 08 y Consigna Integrador).
abstract final class MetricsCsvExporter {
  static const String header =
      'code,area,status,priority,location,created_at,attention_hours';

  /// Genera el contenido CSV RFC-4180 para la lista de [tickets] indicada.
  static String exportWithoutPii(List<Ticket> tickets) {
    final buffer = StringBuffer()..writeln(header);
    for (final t in tickets) {
      final hours = t.attentionHours == null
          ? ''
          : t.attentionHours!.toStringAsFixed(2);
      buffer.writeln(
        [
          _escape(t.code),
          _escape(t.area.name),
          _escape(t.status.name),
          _escape(t.priority.name),
          _escape(t.location),
          _escape(t.createdAt.toUtc().toIso8601String()),
          hours,
        ].join(','),
      );
    }
    return buffer.toString();
  }

  static String _escape(String value) {
    final sanitized = value.replaceAll('\r', ' ').replaceAll('\n', ' ');
    if (sanitized.contains(',') || sanitized.contains('"')) {
      return '"${sanitized.replaceAll('"', '""')}"';
    }
    return sanitized;
  }
}
