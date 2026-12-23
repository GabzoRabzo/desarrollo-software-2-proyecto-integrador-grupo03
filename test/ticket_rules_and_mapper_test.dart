import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/ticket_firestore_mapper.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/ticket_rules.dart';

void main() {
  const req = InMemoryAuthRepository.demoRequester;
  const tec = InMemoryAuthRepository.demoTechnician; // assignedArea: 'network'
  const adm = InMemoryAuthRepository.demoAdmin;

  Ticket sampleTicket({
    TicketStatus status = TicketStatus.pending,
    ServiceArea area = ServiceArea.network,
    String? assignedTechId,
    bool hasBeenAssigned = false,
  }) {
    final now = DateTime(2026, 12, 23, 10, 0);
    return Ticket(
      id: 'tkt-test',
      code: 'RCU-0099',
      title: 'Caída de enlace en Pabellón IN',
      description: 'Sin conexión a Internet en laboratorio 304.',
      area: area,
      location: 'Pabellón IN - 304',
      status: status,
      priority: TicketPriority.normal,
      requesterId: req.uid,
      requesterName: req.displayName,
      assignedTechnicianId: assignedTechId,
      hasBeenAssigned: hasBeenAssigned,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('Bloque 3 — Reglas de negocio RCU (TicketRules)', () {
    test('permite autoasignación de técnico solo si coincide el área y está pendiente', () {
      final netPending = sampleTicket(area: ServiceArea.network);
      expect(() => TicketRules.validateSelfAssign(netPending, tec), returnsNormally);

      final hardwarePending = sampleTicket(area: ServiceArea.hardware);
      expect(
        () => TicketRules.validateSelfAssign(hardwarePending, tec),
        throwsA(isA<TicketRuleException>()),
      );

      // Un solicitante nunca puede autoasignarse
      expect(
        () => TicketRules.validateSelfAssign(netPending, req),
        throwsA(isA<TicketRuleException>()),
      );
    });

    test('bloquea cambio de prioridad tras la primera asignación (regla RCU)', () {
      final unassigned = sampleTicket(hasBeenAssigned: false);
      expect(() => TicketRules.validatePriorityChange(unassigned, adm), returnsNormally);
      expect(
        () => TicketRules.validatePriorityChange(unassigned, tec),
        throwsA(isA<TicketRuleException>()),
      );

      final alreadyAssigned = sampleTicket(
        status: TicketStatus.assigned,
        assignedTechId: tec.uid,
        hasBeenAssigned: true,
      );
      expect(
        () => TicketRules.validatePriorityChange(alreadyAssigned, adm),
        throwsA(isA<TicketRuleException>()),
      );
    });

    test('exige solución obligatoria (>= 5 chars) al pasar de resolved a closed', () {
      final resolved = sampleTicket(
        status: TicketStatus.resolved,
        assignedTechId: tec.uid,
        hasBeenAssigned: true,
      );

      expect(
        () => TicketRules.validateStatusTransition(
          ticket: resolved,
          nextStatus: TicketStatus.closed,
          actor: tec,
          solution: 'ok',
        ),
        throwsA(isA<TicketRuleException>()),
      );

      expect(
        () => TicketRules.validateStatusTransition(
          ticket: resolved,
          nextStatus: TicketStatus.closed,
          actor: tec,
          solution: 'Se reemplazó el patch cord Cat6 dañado.',
        ),
        returnsNormally,
      );
    });

    test('los estados closed y cancelled son terminales e inmutables', () {
      final closed = sampleTicket(
        status: TicketStatus.closed,
        assignedTechId: tec.uid,
        hasBeenAssigned: true,
      );

      expect(
        () => TicketRules.validateStatusTransition(
          ticket: closed,
          nextStatus: TicketStatus.inProgress,
          actor: adm,
        ),
        throwsA(isA<TicketRuleException>()),
      );
      expect(
        () => TicketRules.validateAdminAssign(closed, adm),
        throwsA(isA<TicketRuleException>()),
      );
    });

    test('solicitante solo puede cancelar su propio ticket si está pendiente', () {
      final pending = sampleTicket(status: TicketStatus.pending);
      expect(
        () => TicketRules.validateStatusTransition(
          ticket: pending,
          nextStatus: TicketStatus.cancelled,
          actor: req,
        ),
        returnsNormally,
      );

      final inProgress = sampleTicket(
        status: TicketStatus.inProgress,
        assignedTechId: tec.uid,
        hasBeenAssigned: true,
      );
      expect(
        () => TicketRules.validateStatusTransition(
          ticket: inProgress,
          nextStatus: TicketStatus.cancelled,
          actor: req,
        ),
        throwsA(isA<TicketRuleException>()),
      );
    });
  });

  group('Bloque 3 — TicketFirestoreMapper', () {
    test('serializa y deserializa Ticket y TicketEvent preservando Timestamp', () {
      final original = sampleTicket(
        status: TicketStatus.resolved,
        assignedTechId: tec.uid,
        hasBeenAssigned: true,
      ).copyWith(
        photoUrl: 'https://res.cloudinary.com/demo/image/upload/rcu.jpg',
        solution: 'Switch reiniciado y puerto verificado.',
        resolvedAt: DateTime(2026, 12, 23, 12, 30),
      );

      final map = TicketFirestoreMapper.ticketToMap(original);
      expect(map['createdAt'], isA<Timestamp>());
      expect(map.containsKey('id'), isFalse);

      final restored = TicketFirestoreMapper.ticketFromMap(original.id, map);
      expect(restored, original);
      expect(restored.attentionHours, closeTo(2.5, 0.01));

      final ev = TicketEvent(
        id: 'ev-1',
        ticketId: original.id,
        type: TicketEventType.statusChanged,
        fromStatus: TicketStatus.inProgress,
        toStatus: TicketStatus.resolved,
        actorId: tec.uid,
        actorName: tec.displayName,
        note: 'Enlace restablecido',
        createdAt: DateTime(2026, 12, 23, 12, 30),
      );
      final evRestored = TicketFirestoreMapper.eventFromMap(
        ev.id,
        ev.ticketId,
        TicketFirestoreMapper.eventToMap(ev),
      );
      expect(evRestored, ev);
    });
  });
}
