import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/ticket_firestore_mapper.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/repositories/ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/ticket_rules.dart';

/// Implementación real de [TicketRepository] sobre Cloud Firestore.
///
/// Aprovecha la caché offline nativa de Firestore (para técnicos trabajando en
/// pabellones o sótanos sin red) y utiliza `WriteBatch` atómicos para actualizar
/// el documento `tickets/{id}` junto con su evento de auditoría en `events/`.
class FirestoreTicketRepository implements TicketRepository {
  FirestoreTicketRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _ticketsCol =>
      _firestore.collection('tickets');

  @override
  Stream<List<Ticket>> watchTicketsForUser(AppUser user) {
    Query<Map<String, dynamic>> query = _ticketsCol;

    // Aislamiento de consulta alineado con firestore.rules:
    // - Solicitante consulta únicamente sus propios tickets.
    // - Técnico y Administrador consultan la bandeja global ordenada por fecha.
    if (user.role == UserRole.requester) {
      query = query.where('requesterId', isEqualTo: user.uid);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => TicketFirestoreMapper.ticketFromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<TicketEvent>> watchTicketEvents(String ticketId) {
    return _ticketsCol
        .doc(ticketId)
        .collection('events')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => TicketFirestoreMapper.eventFromMap(
                  doc.id,
                  ticketId,
                  doc.data(),
                ),
              )
              .toList(),
        );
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
    TicketRules.validateCreate(
      title: title,
      description: description,
      location: location,
    );

    final now = DateTime.now();
    final docRef = _ticketsCol.doc();
    final shortCode =
        'RCU-${(now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';

    final ticket = Ticket(
      id: docRef.id,
      code: shortCode,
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

    final eventRef = docRef.collection('events').doc();
    final createdEvent = TicketEvent(
      id: eventRef.id,
      ticketId: docRef.id,
      type: TicketEventType.created,
      toStatus: TicketStatus.pending,
      actorId: requester.uid,
      actorName: requester.displayName,
      note: 'Incidencia reportada desde ${location.trim()}.',
      createdAt: now,
    );

    final batch = _firestore.batch()
      ..set(docRef, TicketFirestoreMapper.ticketToMap(ticket))
      ..set(eventRef, TicketFirestoreMapper.eventToMap(createdEvent));
    await batch.commit();

    return ticket;
  }

  Future<Ticket> _getTicketOrThrow(String ticketId) async {
    final doc = await _ticketsCol.doc(ticketId).get();
    if (!doc.exists || doc.data() == null) {
      throw const TicketRuleException('No se encontró el ticket solicitado.');
    }
    return TicketFirestoreMapper.ticketFromMap(doc.id, doc.data()!);
  }

  @override
  Future<Ticket> selfAssignTicket({
    required String ticketId,
    required AppUser technician,
  }) async {
    final current = await _getTicketOrThrow(ticketId);
    TicketRules.validateSelfAssign(current, technician);

    final now = DateTime.now();
    final updated = current.copyWith(
      status: TicketStatus.assigned,
      assignedTechnicianId: technician.uid,
      assignedTechnicianName: technician.displayName,
      hasBeenAssigned: true,
      updatedAt: now,
    );

    final docRef = _ticketsCol.doc(ticketId);
    final eventRef = docRef.collection('events').doc();
    final event = TicketEvent(
      id: eventRef.id,
      ticketId: ticketId,
      type: TicketEventType.assigned,
      fromStatus: current.status,
      toStatus: TicketStatus.assigned,
      actorId: technician.uid,
      actorName: technician.displayName,
      note: 'Ticket autoasignado por ${technician.displayName}.',
      createdAt: now,
    );

    final batch = _firestore.batch()
      ..set(docRef, TicketFirestoreMapper.ticketToMap(updated))
      ..set(eventRef, TicketFirestoreMapper.eventToMap(event));
    await batch.commit();

    return updated;
  }

  @override
  Future<Ticket> assignTechnician({
    required String ticketId,
    required AppUser admin,
    required String technicianId,
    required String technicianName,
  }) async {
    final current = await _getTicketOrThrow(ticketId);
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

    final docRef = _ticketsCol.doc(ticketId);
    final eventRef = docRef.collection('events').doc();
    final event = TicketEvent(
      id: eventRef.id,
      ticketId: ticketId,
      type: isReassign ? TicketEventType.reassigned : TicketEventType.assigned,
      fromStatus: current.status,
      toStatus: nextStatus,
      actorId: admin.uid,
      actorName: admin.displayName,
      note: '${isReassign ? "Reasignado" : "Asignado"} a $technicianName.',
      createdAt: now,
    );

    final batch = _firestore.batch()
      ..set(docRef, TicketFirestoreMapper.ticketToMap(updated))
      ..set(eventRef, TicketFirestoreMapper.eventToMap(event));
    await batch.commit();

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
    final current = await _getTicketOrThrow(ticketId);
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

    final eventType = switch (nextStatus) {
      TicketStatus.closed => TicketEventType.closed,
      TicketStatus.cancelled => TicketEventType.cancelled,
      _ => TicketEventType.statusChanged,
    };

    final docRef = _ticketsCol.doc(ticketId);
    final eventRef = docRef.collection('events').doc();
    final event = TicketEvent(
      id: eventRef.id,
      ticketId: ticketId,
      type: eventType,
      fromStatus: current.status,
      toStatus: nextStatus,
      actorId: actor.uid,
      actorName: actor.displayName,
      note: solution?.trim().isNotEmpty == true
          ? solution!.trim()
          : 'Cambio de estado a ${nextStatus.name}.',
      createdAt: now,
    );

    final batch = _firestore.batch()
      ..set(docRef, TicketFirestoreMapper.ticketToMap(updated))
      ..set(eventRef, TicketFirestoreMapper.eventToMap(event));
    await batch.commit();

    return updated;
  }

  @override
  Future<Ticket> updatePriority({
    required String ticketId,
    required TicketPriority priority,
    required AppUser admin,
  }) async {
    final current = await _getTicketOrThrow(ticketId);
    TicketRules.validatePriorityChange(current, admin);

    final now = DateTime.now();
    final updated = current.copyWith(
      priority: priority,
      updatedAt: now,
    );

    final docRef = _ticketsCol.doc(ticketId);
    final eventRef = docRef.collection('events').doc();
    final event = TicketEvent(
      id: eventRef.id,
      ticketId: ticketId,
      type: TicketEventType.priorityChanged,
      fromStatus: current.status,
      toStatus: current.status,
      actorId: admin.uid,
      actorName: admin.displayName,
      note: 'Prioridad actualizada de ${current.priority.name} a ${priority.name}.',
      createdAt: now,
    );

    final batch = _firestore.batch()
      ..set(docRef, TicketFirestoreMapper.ticketToMap(updated))
      ..set(eventRef, TicketFirestoreMapper.eventToMap(event));
    await batch.commit();

    return updated;
  }
}
