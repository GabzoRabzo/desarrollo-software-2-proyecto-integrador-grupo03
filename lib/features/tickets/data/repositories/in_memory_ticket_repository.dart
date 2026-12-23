import 'dart:async';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/repositories/ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/ticket_rules.dart';

/// Repositorio en memoria de tickets RCU con datos sintéticos realistas de la
/// UNSAAC para desarrollo offline, demostraciones rápidas y pruebas automatizadas.
class InMemoryTicketRepository implements TicketRepository {
  InMemoryTicketRepository({
    this.latency = const Duration(milliseconds: 120),
    List<Ticket>? initialTickets,
  }) {
    if (initialTickets != null) {
      _tickets.addAll(initialTickets);
    } else {
      _seedDemoData();
    }
  }

  final Duration latency;
  final List<Ticket> _tickets = [];
  final Map<String, List<TicketEvent>> _eventsByTicket = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _counter = 100;

  void _seedDemoData() {
    final now = DateTime.now();
    const req = InMemoryAuthRepository.demoRequester;
    const tec = InMemoryAuthRepository.demoTechnician;

    final seed = [
      Ticket(
        id: 'tkt-001',
        code: 'RCU-0001',
        title: 'Sin acceso a Internet en Aula IN-304',
        description:
            'Las 20 estaciones del laboratorio de Desarrollo de Software II perdieron salida a Internet antes de clase.',
        area: ServiceArea.network,
        location: 'Pabellón IN - Aula 304',
        status: TicketStatus.pending,
        priority: TicketPriority.high,
        requesterId: req.uid,
        requesterName: req.displayName,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      Ticket(
        id: 'tkt-002',
        code: 'RCU-0002',
        title: 'Switch de piso 2 con puerto uplink dañado',
        description:
            'El LED del puerto SFP parpadea en ámbar y corta el enlace del ala norte.',
        area: ServiceArea.cabling,
        location: 'Pabellón de Ingeniería - Piso 2',
        status: TicketStatus.assigned,
        priority: TicketPriority.critical,
        requesterId: req.uid,
        requesterName: req.displayName,
        assignedTechnicianId: tec.uid,
        assignedTechnicianName: tec.displayName,
        hasBeenAssigned: true,
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
      Ticket(
        id: 'tkt-003',
        code: 'RCU-0003',
        title: 'Activación de Microsoft Office 365 en Secretaría',
        description:
            'La PC administrativa muestra aviso de licencia expirada al emitir constancias.',
        area: ServiceArea.software,
        location: 'EPIIS - Secretaría Académica',
        status: TicketStatus.inProgress,
        priority: TicketPriority.normal,
        requesterId: 'demo-req-002',
        requesterName: 'Secretaría EPIIS (Demo)',
        assignedTechnicianId: tec.uid,
        assignedTechnicianName: tec.displayName,
        hasBeenAssigned: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      Ticket(
        id: 'tkt-004',
        code: 'RCU-0004',
        title: 'Mantenimiento preventivo PC de Dirección',
        description:
            'Equipo presenta sobrecalentamiento y lentitud al iniciar sesión institucional.',
        area: ServiceArea.hardware,
        location: 'Dirección de Escuela - Pabellón IN',
        status: TicketStatus.resolved,
        priority: TicketPriority.low,
        requesterId: req.uid,
        requesterName: req.displayName,
        assignedTechnicianId: tec.uid,
        assignedTechnicianName: tec.displayName,
        hasBeenAssigned: true,
        solution:
            'Limpieza interna, cambio de pasta térmica y actualización de controladores.',
        createdAt: now.subtract(const Duration(days: 2, hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 8)),
        resolvedAt: now.subtract(const Duration(hours: 8)),
      ),
      Ticket(
        id: 'tkt-005',
        code: 'RCU-0005',
        title: 'Cable UTP Cat6 roto en punto de red de Biblioteca',
        description:
            'Conector RJ45 desprendido en el módulo de consulta 4.',
        area: ServiceArea.cabling,
        location: 'Biblioteca Central - Sala 2',
        status: TicketStatus.closed,
        priority: TicketPriority.normal,
        requesterId: req.uid,
        requesterName: req.displayName,
        assignedTechnicianId: tec.uid,
        assignedTechnicianName: tec.displayName,
        hasBeenAssigned: true,
        solution:
            'Se crimpeó nuevo conector RJ45 Cat6 y se certificó enlace Gigabit a 1000 Mbps.',
        createdAt: now.subtract(const Duration(days: 4, hours: 2)),
        updatedAt: now.subtract(const Duration(days: 3, hours: 20)),
        resolvedAt: now.subtract(const Duration(days: 3, hours: 21)),
        closedAt: now.subtract(const Duration(days: 3, hours: 20)),
      ),
      Ticket(
        id: 'tkt-006',
        code: 'RCU-0006',
        title: 'Caída intermitente de Wi-Fi institucional',
        description:
            'El punto de acceso del pasadizo desconecta laptops cada 10 minutos.',
        area: ServiceArea.network,
        location: 'Pabellón de Ciencias - Piso 1',
        status: TicketStatus.pending,
        priority: TicketPriority.normal,
        requesterId: 'demo-req-003',
        requesterName: 'Laboratorio Física (Demo)',
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
    ];

    _tickets.addAll(seed);
    for (final t in seed) {
      _eventsByTicket[t.id] = [
        TicketEvent(
          id: 'ev-${t.id}-1',
          ticketId: t.id,
          type: TicketEventType.created,
          toStatus: TicketStatus.pending,
          actorId: t.requesterId,
          actorName: t.requesterName,
          note: 'Reporte creado desde ${t.location}.',
          createdAt: t.createdAt,
        ),
        if (t.hasBeenAssigned && t.assignedTechnicianName != null)
          TicketEvent(
            id: 'ev-${t.id}-2',
            ticketId: t.id,
            type: TicketEventType.assigned,
            fromStatus: TicketStatus.pending,
            toStatus: TicketStatus.assigned,
            actorId: t.assignedTechnicianId ?? 'demo-tec-001',
            actorName: t.assignedTechnicianName!,
            note: 'Asignado a ${t.assignedTechnicianName!}.',
            createdAt: t.createdAt.add(const Duration(minutes: 25)),
          ),
        if (t.status == TicketStatus.closed && t.solution != null)
          TicketEvent(
            id: 'ev-${t.id}-3',
            ticketId: t.id,
            type: TicketEventType.closed,
            fromStatus: TicketStatus.resolved,
            toStatus: TicketStatus.closed,
            actorId: t.assignedTechnicianId ?? 'demo-tec-001',
            actorName: t.assignedTechnicianName ?? 'Técnico RCU',
            note: t.solution,
            createdAt: t.closedAt ?? t.updatedAt,
          ),
      ];
    }
  }

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  List<Ticket> _visibleFor(AppUser user) {
    final list = user.role == UserRole.requester
        ? _tickets.where((t) => t.requesterId == user.uid).toList()
        : List<Ticket>.of(_tickets);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<Ticket>.unmodifiable(list);
  }

  @override
  Stream<List<Ticket>> watchTicketsForUser(AppUser user) async* {
    yield _visibleFor(user);
    await for (final _ in _changes.stream) {
      yield _visibleFor(user);
    }
  }

  @override
  Stream<List<TicketEvent>> watchTicketEvents(String ticketId) async* {
    yield List<TicketEvent>.unmodifiable(_eventsByTicket[ticketId] ?? const []);
    await for (final _ in _changes.stream) {
      yield List<TicketEvent>.unmodifiable(
        _eventsByTicket[ticketId] ?? const [],
      );
    }
  }

  void _appendEvent(TicketEvent event) {
    _eventsByTicket.putIfAbsent(event.ticketId, () => []).add(event);
  }

  int _indexOrThrow(String ticketId) {
    final idx = _tickets.indexWhere((t) => t.id == ticketId);
    if (idx < 0) {
      throw const TicketRuleException('No se encontró el ticket solicitado.');
    }
    return idx;
  }

  @override
  Future<Ticket> createTicket({
    required AppUser requester,
    required String title,
    required String description,
    required ServiceArea area,
    required String location,
    String? photoUrl,
  }) async {
    await _delay();
    TicketRules.validateCreate(
      title: title,
      description: description,
      location: location,
    );

    _counter++;
    final now = DateTime.now();
    final id = 'tkt-$_counter';
    final code = 'RCU-${_counter.toString().padLeft(4, '0')}';

    final ticket = Ticket(
      id: id,
      code: code,
      title: title.trim(),
      description: description.trim(),
      area: area,
      location: location.trim(),
      status: TicketStatus.pending,
      priority: TicketPriority.normal,
      photoUrl: photoUrl,
      requesterId: requester.uid,
      requesterName: requester.displayName,
      createdAt: now,
      updatedAt: now,
    );

    _tickets.insert(0, ticket);
    _appendEvent(
      TicketEvent(
        id: 'ev-$id-1',
        ticketId: id,
        type: TicketEventType.created,
        toStatus: TicketStatus.pending,
        actorId: requester.uid,
        actorName: requester.displayName,
        note: 'Incidencia reportada desde ${location.trim()}.',
        createdAt: now,
      ),
    );
    _changes.add(null);
    return ticket;
  }

  @override
  Future<Ticket> selfAssignTicket({
    required String ticketId,
    required AppUser technician,
  }) async {
    await _delay();
    final idx = _indexOrThrow(ticketId);
    final current = _tickets[idx];
    TicketRules.validateSelfAssign(current, technician);

    final now = DateTime.now();
    final updated = current.copyWith(
      status: TicketStatus.assigned,
      assignedTechnicianId: technician.uid,
      assignedTechnicianName: technician.displayName,
      hasBeenAssigned: true,
      updatedAt: now,
    );
    _tickets[idx] = updated;
    _appendEvent(
      TicketEvent(
        id: 'ev-$ticketId-${now.microsecondsSinceEpoch}',
        ticketId: ticketId,
        type: TicketEventType.assigned,
        fromStatus: current.status,
        toStatus: TicketStatus.assigned,
        actorId: technician.uid,
        actorName: technician.displayName,
        note: 'Ticket autoasignado por ${technician.displayName}.',
        createdAt: now,
      ),
    );
    _changes.add(null);
    return updated;
  }

  @override
  Future<Ticket> assignTechnician({
    required String ticketId,
    required AppUser admin,
    required String technicianId,
    required String technicianName,
  }) async {
    await _delay();
    final idx = _indexOrThrow(ticketId);
    final current = _tickets[idx];
    TicketRules.validateAdminAssign(current, admin);

    final now = DateTime.now();
    final isReassign = current.assignedTechnicianId != null;
    final nextStatus = current.status == TicketStatus.pending
        ? TicketStatus.assigned
        : current.status;

    final updated = current.copyWith(
      status: nextStatus,
      assignedTechnicianId: technicianId,
      assignedTechnicianName: technicianName,
      hasBeenAssigned: true,
      updatedAt: now,
    );
    _tickets[idx] = updated;
    _appendEvent(
      TicketEvent(
        id: 'ev-$ticketId-${now.microsecondsSinceEpoch}',
        ticketId: ticketId,
        type: isReassign ? TicketEventType.reassigned : TicketEventType.assigned,
        fromStatus: current.status,
        toStatus: nextStatus,
        actorId: admin.uid,
        actorName: admin.displayName,
        note: '${isReassign ? "Reasignado" : "Asignado"} a $technicianName.',
        createdAt: now,
      ),
    );
    _changes.add(null);
    return updated;
  }

  @override
  Future<Ticket> updateStatus({
    required String ticketId,
    required TicketStatus nextStatus,
    required AppUser actor,
    String? solution,
    String? solutionPhotoUrl,
  }) async {
    await _delay();
    final idx = _indexOrThrow(ticketId);
    final current = _tickets[idx];
    TicketRules.validateStatusTransition(
      ticket: current,
      nextStatus: nextStatus,
      actor: actor,
      solution: solution,
    );

    final now = DateTime.now();
    final updated = current.copyWith(
      status: nextStatus,
      solution: solution?.trim().isNotEmpty == true
          ? solution!.trim()
          : current.solution,
      solutionPhotoUrl: solutionPhotoUrl ?? current.solutionPhotoUrl,
      updatedAt: now,
      resolvedAt: nextStatus == TicketStatus.resolved
          ? now
          : (nextStatus == TicketStatus.closed && current.resolvedAt == null
              ? now
              : current.resolvedAt),
      closedAt: nextStatus == TicketStatus.closed ? now : current.closedAt,
    );
    _tickets[idx] = updated;
    _appendEvent(
      TicketEvent(
        id: 'ev-$ticketId-${now.microsecondsSinceEpoch}',
        ticketId: ticketId,
        type: switch (nextStatus) {
          TicketStatus.closed => TicketEventType.closed,
          TicketStatus.cancelled => TicketEventType.cancelled,
          _ => TicketEventType.statusChanged,
        },
        fromStatus: current.status,
        toStatus: nextStatus,
        actorId: actor.uid,
        actorName: actor.displayName,
        note: solution?.trim().isNotEmpty == true
            ? solution!.trim()
            : 'Estado cambiado a ${nextStatus.name}.',
        createdAt: now,
      ),
    );
    _changes.add(null);
    return updated;
  }

  @override
  Future<Ticket> updatePriority({
    required String ticketId,
    required TicketPriority priority,
    required AppUser admin,
  }) async {
    await _delay();
    final idx = _indexOrThrow(ticketId);
    final current = _tickets[idx];
    TicketRules.validatePriorityChange(current, admin);

    final now = DateTime.now();
    final updated = current.copyWith(
      priority: priority,
      updatedAt: now,
    );
    _tickets[idx] = updated;
    _appendEvent(
      TicketEvent(
        id: 'ev-$ticketId-${now.microsecondsSinceEpoch}',
        ticketId: ticketId,
        type: TicketEventType.priorityChanged,
        fromStatus: current.status,
        toStatus: current.status,
        actorId: admin.uid,
        actorName: admin.displayName,
        note: 'Prioridad cambiada a ${priority.name}.',
        createdAt: now,
      ),
    );
    _changes.add(null);
    return updated;
  }
}
