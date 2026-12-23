import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket_event.dart';

/// Mapeador bidireccional seguro entre documentos de Cloud Firestore y entidades
/// puras del dominio ([Ticket] y [TicketEvent]).
abstract final class TicketFirestoreMapper {
  static DateTime _parseDate(Object? raw, {DateTime? fallback}) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) {
      return DateTime.tryParse(raw) ?? fallback ?? DateTime.now();
    }
    return fallback ?? DateTime.now();
  }

  static DateTime? _parseNullableDate(Object? raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  /// Convierte un mapa de Firestore en un [Ticket] inmutable.
  static Ticket ticketFromMap(String id, Map<String, dynamic> map) {
    return Ticket(
      id: id,
      code: (map['code'] as String?) ?? 'RCU-${id.substring(0, id.length >= 4 ? 4 : id.length).toUpperCase()}',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      area: ServiceArea.fromString(map['area'] as String?),
      location: (map['location'] as String?) ?? 'UNSAAC',
      status: TicketStatus.fromString(map['status'] as String?),
      priority: TicketPriority.fromString(map['priority'] as String?),
      photoUrl: map['photoUrl'] as String?,
      solutionPhotoUrl: map['solutionPhotoUrl'] as String?,
      solution: map['solution'] as String?,
      requesterId: (map['requesterId'] as String?) ?? '',
      requesterName: (map['requesterName'] as String?) ?? 'Usuario UNSAAC',
      assignedTechnicianId: map['assignedTechnicianId'] as String?,
      assignedTechnicianName: map['assignedTechnicianName'] as String?,
      hasBeenAssigned: (map['hasBeenAssigned'] as bool?) ?? false,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
      resolvedAt: _parseNullableDate(map['resolvedAt']),
      closedAt: _parseNullableDate(map['closedAt']),
    );
  }

  /// Serializa un [Ticket] a campos compatibles con `firestore.rules`.
  /// El identificador `id` es el ID del documento y no se duplica como campo.
  static Map<String, dynamic> ticketToMap(Ticket ticket) {
    return {
      'code': ticket.code,
      'title': ticket.title,
      'description': ticket.description,
      'area': ticket.area.name,
      'location': ticket.location,
      'status': ticket.status.name,
      'priority': ticket.priority.name,
      'photoUrl': ticket.photoUrl,
      'solutionPhotoUrl': ticket.solutionPhotoUrl,
      'solution': ticket.solution,
      'requesterId': ticket.requesterId,
      'requesterName': ticket.requesterName,
      'assignedTechnicianId': ticket.assignedTechnicianId,
      'assignedTechnicianName': ticket.assignedTechnicianName,
      'hasBeenAssigned': ticket.hasBeenAssigned,
      'createdAt': Timestamp.fromDate(ticket.createdAt),
      'updatedAt': Timestamp.fromDate(ticket.updatedAt),
      if (ticket.resolvedAt != null)
        'resolvedAt': Timestamp.fromDate(ticket.resolvedAt!),
      if (ticket.closedAt != null)
        'closedAt': Timestamp.fromDate(ticket.closedAt!),
    };
  }

  /// Convierte un mapa de Firestore en un evento de auditoría [TicketEvent].
  static TicketEvent eventFromMap(
    String id,
    String ticketId,
    Map<String, dynamic> map,
  ) {
    return TicketEvent(
      id: id,
      ticketId: ticketId,
      type: TicketEventType.fromString(map['type'] as String?),
      fromStatus: map['fromStatus'] != null
          ? TicketStatus.fromString(map['fromStatus'] as String?)
          : null,
      toStatus: map['toStatus'] != null
          ? TicketStatus.fromString(map['toStatus'] as String?)
          : null,
      actorId: (map['actorId'] as String?) ?? '',
      actorName: (map['actorName'] as String?) ?? 'Sistema',
      note: map['note'] as String?,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  /// Serializa un [TicketEvent] para anexarlo a `tickets/{id}/events`.
  static Map<String, dynamic> eventToMap(TicketEvent event) {
    return {
      'type': event.type.name,
      'fromStatus': event.fromStatus?.name,
      'toStatus': event.toStatus?.name,
      'actorId': event.actorId,
      'actorName': event.actorName,
      'note': event.note,
      'createdAt': Timestamp.fromDate(event.createdAt),
    };
  }
}
