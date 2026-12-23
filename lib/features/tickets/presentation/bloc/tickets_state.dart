import 'package:equatable/equatable.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Estados sellados del flujo de incidencias RCU.
sealed class TicketsState extends Equatable {
  const TicketsState();

  @override
  List<Object?> get props => [];
}

final class TicketsInitial extends TicketsState {
  const TicketsInitial();
}

final class TicketsLoading extends TicketsState {
  const TicketsLoading();
}

/// Estado operativo con tickets sincronizados, filtros locales y bandera [isSaving].
final class TicketsReady extends TicketsState {
  const TicketsReady({
    required this.tickets,
    this.searchQuery = '',
    this.statusFilter,
    this.areaFilter,
    this.priorityFilter,
    this.isSaving = false,
    this.feedbackMessage,
  });

  final List<Ticket> tickets;
  final String searchQuery;
  final TicketStatus? statusFilter;
  final ServiceArea? areaFilter;
  final TicketPriority? priorityFilter;

  /// Permite mostrar barra de guardado sin destruir ni parpadear la lista (Guía 02 Reto 2).
  final bool isSaving;
  final String? feedbackMessage;

  /// Lista derivada filtrada por búsqueda, estado, área y prioridad.
  List<Ticket> get visibleTickets {
    final q = searchQuery.trim().toLowerCase();
    return tickets.where((t) {
      if (statusFilter != null && t.status != statusFilter) return false;
      if (areaFilter != null && t.area != areaFilter) return false;
      if (priorityFilter != null && t.priority != priorityFilter) return false;
      if (q.isNotEmpty) {
        final matchCode = t.code.toLowerCase().contains(q);
        final matchTitle = t.title.toLowerCase().contains(q);
        final matchLocation = t.location.toLowerCase().contains(q);
        final matchDesc = t.description.toLowerCase().contains(q);
        if (!matchCode && !matchTitle && !matchLocation && !matchDesc) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  TicketsReady copyWith({
    List<Ticket>? tickets,
    String? searchQuery,
    TicketStatus? statusFilter,
    ServiceArea? areaFilter,
    TicketPriority? priorityFilter,
    bool clearStatusFilter = false,
    bool clearAreaFilter = false,
    bool clearPriorityFilter = false,
    bool? isSaving,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return TicketsReady(
      tickets: tickets ?? this.tickets,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      areaFilter: clearAreaFilter ? null : (areaFilter ?? this.areaFilter),
      priorityFilter:
          clearPriorityFilter ? null : (priorityFilter ?? this.priorityFilter),
      isSaving: isSaving ?? this.isSaving,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        tickets,
        searchQuery,
        statusFilter,
        areaFilter,
        priorityFilter,
        isSaving,
        feedbackMessage,
      ];
}

/// Estado de error que conserva [lastReadyState] para no perder la lista en pantalla.
final class TicketsFailure extends TicketsState {
  const TicketsFailure({
    required this.message,
    this.lastReadyState,
  });

  final String message;
  final TicketsReady? lastReadyState;

  @override
  List<Object?> get props => [message, lastReadyState];
}
