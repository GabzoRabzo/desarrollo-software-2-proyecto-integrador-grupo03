import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Tipos de eventos inmutables registrados en la bitácora del ticket (`events`).
enum TicketEventType {
  created,
  assigned,
  reassigned,
  statusChanged,
  priorityChanged,
  closed,
  cancelled;

  static TicketEventType fromString(String? raw) {
    return switch (raw?.trim()) {
      'assigned' => TicketEventType.assigned,
      'reassigned' => TicketEventType.reassigned,
      'statusChanged' => TicketEventType.statusChanged,
      'priorityChanged' => TicketEventType.priorityChanged,
      'closed' => TicketEventType.closed,
      'cancelled' => TicketEventType.cancelled,
      _ => TicketEventType.created,
    };
  }
}

/// Registro de auditoría que alimenta la línea de tiempo visual de cada ticket.
///
/// Inspirado en la tabla `wp_rcu_ticket_events` del sistema web RCU, adaptado a
/// la subcolección `tickets/{ticketId}/events/{eventId}` en Cloud Firestore.
class TicketEvent extends Equatable {
  const TicketEvent({
    required this.id,
    required this.ticketId,
    required this.type,
    required this.actorId,
    required this.actorName,
    required this.createdAt,
    this.fromStatus,
    this.toStatus,
    this.note,
  });

  final String id;
  final String ticketId;
  final TicketEventType type;
  final TicketStatus? fromStatus;
  final TicketStatus? toStatus;
  final String actorId;
  final String actorName;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        ticketId,
        type,
        fromStatus,
        toStatus,
        actorId,
        actorName,
        note,
        createdAt,
      ];
}
