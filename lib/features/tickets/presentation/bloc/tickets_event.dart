import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Eventos sellados para la gestión reactiva de incidencias RCU (Guía 02 y 06).
sealed class TicketsEvent extends Equatable {
  const TicketsEvent();

  @override
  List<Object?> get props => [];
}

/// Inicia la suscripción reactiva (`emit.forEach`) de tickets visibles para [user].
final class TicketsWatchRequested extends TicketsEvent {
  const TicketsWatchRequested(this.user);

  final AppUser user;

  @override
  List<Object?> get props => [user];
}

/// Crea una nueva incidencia reportada por un usuario UNSAAC.
final class TicketCreated extends TicketsEvent {
  const TicketCreated({
    required this.requester,
    required this.title,
    required this.description,
    required this.area,
    required this.location,
    this.photoUrl,
  });

  final AppUser requester;
  final String title;
  final String description;
  final ServiceArea area;
  final String location;
  final String? photoUrl;

  @override
  List<Object?> get props =>
      [requester, title, description, area, location, photoUrl];
}

/// Técnico o admin se autoasigna un ticket pendiente.
final class TicketSelfAssigned extends TicketsEvent {
  const TicketSelfAssigned({
    required this.ticketId,
    required this.technician,
  });

  final String ticketId;
  final AppUser technician;

  @override
  List<Object?> get props => [ticketId, technician];
}

/// Administrador asigna o reasigna un técnico específico.
final class TicketTechnicianAssigned extends TicketsEvent {
  const TicketTechnicianAssigned({
    required this.ticketId,
    required this.admin,
    required this.technicianId,
    required this.technicianName,
  });

  final String ticketId;
  final AppUser admin;
  final String technicianId;
  final String technicianName;

  @override
  List<Object?> get props => [ticketId, admin, technicianId, technicianName];
}

/// Cambio de estado del ticket (con solución obligatoria al cerrar).
final class TicketStatusUpdated extends TicketsEvent {
  const TicketStatusUpdated({
    required this.ticketId,
    required this.nextStatus,
    required this.actor,
    this.solution,
    this.solutionPhotoUrl,
  });

  final String ticketId;
  final TicketStatus nextStatus;
  final AppUser actor;
  final String? solution;
  final String? solutionPhotoUrl;

  @override
  List<Object?> get props =>
      [ticketId, nextStatus, actor, solution, solutionPhotoUrl];
}

/// Cambio de prioridad por el administrador (bloqueado tras primera asignación).
final class TicketPriorityUpdated extends TicketsEvent {
  const TicketPriorityUpdated({
    required this.ticketId,
    required this.priority,
    required this.admin,
  });

  final String ticketId;
  final TicketPriority priority;
  final AppUser admin;

  @override
  List<Object?> get props => [ticketId, priority, admin];
}

/// Búsqueda en tiempo real por código (`RCU-0001`), título o pabellón.
final class TicketsSearchChanged extends TicketsEvent {
  const TicketsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Actualización de filtros interactivos de bandeja (estado, área, prioridad).
final class TicketsFiltersChanged extends TicketsEvent {
  const TicketsFiltersChanged({
    this.statusFilter,
    this.areaFilter,
    this.priorityFilter,
    this.clearStatus = false,
    this.clearArea = false,
    this.clearPriority = false,
  });

  final TicketStatus? statusFilter;
  final ServiceArea? areaFilter;
  final TicketPriority? priorityFilter;
  final bool clearStatus;
  final bool clearArea;
  final bool clearPriority;

  @override
  List<Object?> get props => [
        statusFilter,
        areaFilter,
        priorityFilter,
        clearStatus,
        clearArea,
        clearPriority,
      ];
}
