import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket_event.dart';

/// Contrato reactivo de persistencia de incidencias RCU y su bitácora de auditoría.
abstract interface class TicketRepository {
  /// Stream en tiempo real de tickets visibles según el rol del [user].
  Stream<List<Ticket>> watchTicketsForUser(AppUser user);

  /// Stream en tiempo real de la línea de tiempo de auditoría de un ticket.
  Stream<List<TicketEvent>> watchTicketEvents(String ticketId);

  /// Crea un nuevo ticket en estado `pending` y prioridad `normal`, generando su primer evento.
  Future<Ticket> createTicket({
    required AppUser requester,
    required String title,
    required String description,
    required ServiceArea area,
    required String location,
    String? photoUrl,
  });

  /// Permite a un técnico (o admin) autoasignarse un ticket pendiente de su área.
  Future<Ticket> selfAssignTicket({
    required String ticketId,
    required AppUser technician,
  });

  /// Permite al administrador asignar o reasignar un técnico a un ticket abierto.
  Future<Ticket> assignTechnician({
    required String ticketId,
    required AppUser admin,
    required String technicianId,
    required String technicianName,
  });

  /// Avanza el estado del ticket respetando [TicketRules] y registra evento de auditoría.
  Future<Ticket> updateStatus({
    required String ticketId,
    required TicketStatus nextStatus,
    required AppUser actor,
    String? solution,
    String? solutionPhotoUrl,
  });

  /// Cambia la prioridad del ticket (solo admin y antes de la primera asignación).
  Future<Ticket> updatePriority({
    required String ticketId,
    required TicketPriority priority,
    required AppUser admin,
  });
}
