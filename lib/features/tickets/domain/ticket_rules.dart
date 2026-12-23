import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Excepción de dominio lanzada cuando se intenta infringir una regla de negocio RCU.
class TicketRuleException extends Equatable implements Exception {
  const TicketRuleException(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'TicketRuleException: $message';
}

/// Motor puro de reglas de negocio y máquina de estados de **RCU Móvil UNSAAC**.
///
/// Centralizar estas reglas en el dominio garantiza que se apliquen igual en
/// memoria, en Firestore y en las pruebas unitarias, facilitando su explicación
/// durante la sustentación.
abstract final class TicketRules {
  /// Mapa oficial de transiciones válidas de estado (inspirado en RCU 04-flujos).
  static const Map<TicketStatus, Set<TicketStatus>> allowedTransitions = {
    TicketStatus.pending: {TicketStatus.assigned, TicketStatus.cancelled},
    TicketStatus.assigned: {TicketStatus.inProgress, TicketStatus.cancelled},
    TicketStatus.inProgress: {TicketStatus.resolved, TicketStatus.cancelled},
    TicketStatus.resolved: {TicketStatus.closed, TicketStatus.cancelled},
    TicketStatus.closed: {},
    TicketStatus.cancelled: {},
  };

  /// Valida si [actor] puede crear un reporte con los campos mínimos requeridos.
  static void validateCreate({
    required String title,
    required String description,
    required String location,
  }) {
    if (title.trim().length < 4) {
      throw const TicketRuleException(
        'El título debe tener al menos 4 caracteres.',
      );
    }
    if (description.trim().length < 8) {
      throw const TicketRuleException(
        'Describe el problema con al menos 8 caracteres.',
      );
    }
    if (location.trim().length < 3) {
      throw const TicketRuleException(
        'Indica el pabellón, aula u oficina de la incidencia.',
      );
    }
  }

  /// Valida que un técnico o admin pueda autoasignarse un ticket pendiente.
  static void validateSelfAssign(Ticket ticket, AppUser actor) {
    if (!actor.role.isStaffOrAdmin) {
      throw const TicketRuleException(
        'Solo personal Técnico o Administrador puede autoasignarse tickets.',
      );
    }
    if (ticket.status != TicketStatus.pending) {
      throw const TicketRuleException(
        'Solo es posible autoasignarse tickets en estado Pendiente.',
      );
    }
    if (ticket.assignedTechnicianId != null) {
      throw const TicketRuleException(
        'Este ticket ya tiene un técnico asignado.',
      );
    }
    if (actor.role == UserRole.technician &&
        actor.assignedArea != null &&
        actor.assignedArea!.isNotEmpty &&
        ServiceArea.fromString(actor.assignedArea) != ticket.area) {
      throw const TicketRuleException(
        'Este ticket pertenece a otra área técnica distinta a la tuya.',
      );
    }
  }

  /// Valida que solo un administrador pueda asignar o reasignar técnicos.
  static void validateAdminAssign(Ticket ticket, AppUser actor) {
    if (!actor.role.isAdmin) {
      throw const TicketRuleException(
        'Solo el Administrador RCU puede asignar o reasignar técnicos.',
      );
    }
    if (ticket.status.isTerminal) {
      throw const TicketRuleException(
        'No se puede asignar un técnico a un ticket cerrado o cancelado.',
      );
    }
  }

  /// Regla crítica RCU: la prioridad solo puede cambiar antes de la primera asignación.
  static void validatePriorityChange(Ticket ticket, AppUser actor) {
    if (!actor.role.isAdmin) {
      throw const TicketRuleException(
        'Solo el Administrador RCU puede modificar la prioridad.',
      );
    }
    if (ticket.status.isTerminal) {
      throw const TicketRuleException(
        'No se puede cambiar la prioridad de un ticket cerrado o cancelado.',
      );
    }
    if (ticket.hasBeenAssigned) {
      throw const TicketRuleException(
        'La prioridad quedó bloqueada porque el ticket ya tuvo una asignación.',
      );
    }
  }

  /// Valida la transición de estado, el rol del actor y la solución obligatoria al cerrar.
  static void validateStatusTransition({
    required Ticket ticket,
    required TicketStatus nextStatus,
    required AppUser actor,
    String? solution,
  }) {
    if (ticket.status.isTerminal) {
      throw const TicketRuleException(
        'El ticket se encuentra en estado terminal y ya no puede modificarse.',
      );
    }

    final validNext = allowedTransitions[ticket.status] ?? const {};
    if (!validNext.contains(nextStatus)) {
      throw TicketRuleException(
        'Transición no permitida de ${ticket.status.name} a ${nextStatus.name}.',
      );
    }

    // Permisos por rol sobre cambios de estado
    if (actor.role == UserRole.requester) {
      final isOwnerCancelPending = nextStatus == TicketStatus.cancelled &&
          ticket.status == TicketStatus.pending &&
          ticket.requesterId == actor.uid;
      if (!isOwnerCancelPending) {
        throw const TicketRuleException(
          'Un solicitante solo puede cancelar sus propios tickets pendientes.',
        );
      }
    } else if (actor.role == UserRole.technician) {
      if (ticket.assignedTechnicianId != actor.uid) {
        throw const TicketRuleException(
          'Solo el técnico asignado o un administrador puede cambiar este estado.',
        );
      }
    }

    // Regla RCU: cerrar un ticket exige registrar diagnóstico/solución técnica.
    if (nextStatus == TicketStatus.closed) {
      if (solution == null || solution.trim().length < 5) {
        throw const TicketRuleException(
          'Para cerrar el ticket es obligatorio registrar la solución (mín. 5 caracteres).',
        );
      }
    }
  }
}
