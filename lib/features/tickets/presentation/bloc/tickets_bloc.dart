import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/repositories/ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/ticket_rules.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';

/// Controlador BLoC reactivo para el flujo completo de incidencias RCU.
///
/// Usa `emit.forEach` sobre [TicketRepository.watchTicketsForUser] (Guía 06) y
/// conserva el último estado válido ([TicketsFailure.lastReadyState]) ante
/// cualquier violación de regla o fallo de red.
class TicketsBloc extends Bloc<TicketsEvent, TicketsState> {
  TicketsBloc({required this.repository}) : super(const TicketsInitial()) {
    on<TicketsWatchRequested>(_onWatchRequested);
    on<TicketCreated>(_onTicketCreated);
    on<TicketSelfAssigned>(_onSelfAssigned);
    on<TicketTechnicianAssigned>(_onTechnicianAssigned);
    on<TicketStatusUpdated>(_onStatusUpdated);
    on<TicketPriorityUpdated>(_onPriorityUpdated);
    on<TicketsSearchChanged>(_onSearchChanged);
    on<TicketsFiltersChanged>(_onFiltersChanged);
  }

  final TicketRepository repository;

  TicketsReady? get _lastReady => switch (state) {
        TicketsReady() => state as TicketsReady,
        TicketsFailure(:final lastReadyState) => lastReadyState,
        _ => null,
      };

  Future<void> _onWatchRequested(
    TicketsWatchRequested event,
    Emitter<TicketsState> emit,
  ) async {
    emit(const TicketsLoading());
    await emit.forEach<List<Ticket>>(
      repository.watchTicketsForUser(event.user),
      onData: (tickets) {
        final prev = _lastReady;
        return (prev ?? TicketsReady(tickets: tickets)).copyWith(
          tickets: tickets,
          isSaving: false,
          clearFeedback: true,
        );
      },
      onError: (error, _) => TicketsFailure(
        message: 'No se pudieron sincronizar los tickets: $error',
        lastReadyState: _lastReady,
      ),
    );
  }

  Future<void> _runMutation(
    Emitter<TicketsState> emit,
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    final ready = _lastReady;
    if (ready != null) {
      emit(ready.copyWith(isSaving: true, clearFeedback: true));
    }
    try {
      await action();
      final after = _lastReady;
      if (after != null) {
        emit(after.copyWith(isSaving: false, feedbackMessage: successMessage));
      }
    } on TicketRuleException catch (e) {
      emit(TicketsFailure(message: e.message, lastReadyState: _lastReady));
    } catch (_) {
      emit(
        TicketsFailure(
          message: 'No se pudo completar la operación sobre el ticket.',
          lastReadyState: _lastReady,
        ),
      );
    }
  }

  Future<void> _onTicketCreated(
    TicketCreated event,
    Emitter<TicketsState> emit,
  ) async {
    await _runMutation(
      emit,
      () => repository.createTicket(
        requester: event.requester,
        title: event.title,
        description: event.description,
        area: event.area,
        location: event.location,
        photoUrl: event.photoUrl,
      ),
      successMessage: 'Incidencia reportada correctamente.',
    );
  }

  Future<void> _onSelfAssigned(
    TicketSelfAssigned event,
    Emitter<TicketsState> emit,
  ) async {
    await _runMutation(
      emit,
      () => repository.selfAssignTicket(
        ticketId: event.ticketId,
        technician: event.technician,
      ),
      successMessage: 'Ticket autoasignado exitosamente.',
    );
  }

  Future<void> _onTechnicianAssigned(
    TicketTechnicianAssigned event,
    Emitter<TicketsState> emit,
  ) async {
    await _runMutation(
      emit,
      () => repository.assignTechnician(
        ticketId: event.ticketId,
        admin: event.admin,
        technicianId: event.technicianId,
        technicianName: event.technicianName,
      ),
      successMessage: 'Técnico asignado correctamente.',
    );
  }

  Future<void> _onStatusUpdated(
    TicketStatusUpdated event,
    Emitter<TicketsState> emit,
  ) async {
    await _runMutation(
      emit,
      () => repository.updateStatus(
        ticketId: event.ticketId,
        nextStatus: event.nextStatus,
        actor: event.actor,
        solution: event.solution,
        solutionPhotoUrl: event.solutionPhotoUrl,
      ),
      successMessage: 'Estado del ticket actualizado.',
    );
  }

  Future<void> _onPriorityUpdated(
    TicketPriorityUpdated event,
    Emitter<TicketsState> emit,
  ) async {
    await _runMutation(
      emit,
      () => repository.updatePriority(
        ticketId: event.ticketId,
        priority: event.priority,
        admin: event.admin,
      ),
      successMessage: 'Prioridad actualizada correctamente.',
    );
  }

  void _onSearchChanged(
    TicketsSearchChanged event,
    Emitter<TicketsState> emit,
  ) {
    final ready = _lastReady;
    if (ready != null) {
      emit(ready.copyWith(searchQuery: event.query, clearFeedback: true));
    }
  }

  void _onFiltersChanged(
    TicketsFiltersChanged event,
    Emitter<TicketsState> emit,
  ) {
    final ready = _lastReady;
    if (ready != null) {
      emit(
        ready.copyWith(
          statusFilter: event.statusFilter,
          areaFilter: event.areaFilter,
          priorityFilter: event.priorityFilter,
          clearStatusFilter: event.clearStatus,
          clearAreaFilter: event.clearArea,
          clearPriorityFilter: event.clearPriority,
          clearFeedback: true,
        ),
      );
    }
  }
}
