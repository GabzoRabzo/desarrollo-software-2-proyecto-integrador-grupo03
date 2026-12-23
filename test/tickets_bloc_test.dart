import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';

void main() {
  const req = InMemoryAuthRepository.demoRequester;
  const tec = InMemoryAuthRepository.demoTechnician;
  const adm = InMemoryAuthRepository.demoAdmin;

  group('Bloque 3 — TicketsBloc e InMemoryTicketRepository', () {
    test('aísla los tickets visibles para requester frente a technician', () async {
      final repo = InMemoryTicketRepository(latency: Duration.zero);

      final reqTickets = await repo.watchTicketsForUser(req).first;
      final tecTickets = await repo.watchTicketsForUser(tec).first;

      expect(reqTickets.every((t) => t.requesterId == req.uid), isTrue);
      expect(tecTickets.length, greaterThan(reqTickets.length));
    });

    test('crea ticket, permite autoasignación, cambio de estado y registra auditoría', () async {
      final repo = InMemoryTicketRepository(latency: Duration.zero);
      final bloc = TicketsBloc(repository: repo);

      bloc.add(const TicketsWatchRequested(adm));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state, isA<TicketsReady>());

      final initialCount = (bloc.state as TicketsReady).tickets.length;

      bloc.add(
        const TicketCreated(
          requester: req,
          title: 'Sin señal Wi-Fi en Aula 201',
          description: 'El access point del segundo piso no responde.',
          area: ServiceArea.network,
          location: 'Pabellón IN - Aula 201',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final ready = bloc.state as TicketsReady;
      expect(ready.tickets.length, initialCount + 1);
      final created = ready.tickets.first;
      expect(created.status, TicketStatus.pending);
      expect(created.priority, TicketPriority.normal);

      // Admin sube prioridad antes de asignación
      bloc.add(
        TicketPriorityUpdated(
          ticketId: created.id,
          priority: TicketPriority.critical,
          admin: adm,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(
        (bloc.state as TicketsReady)
            .tickets
            .firstWhere((t) => t.id == created.id)
            .priority,
        TicketPriority.critical,
      );

      // Técnico se autoasigna -> pasa a assigned y bloquea prioridad
      bloc.add(TicketSelfAssigned(ticketId: created.id, technician: tec));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final assigned = (bloc.state as TicketsReady)
          .tickets
          .firstWhere((t) => t.id == created.id);
      expect(assigned.status, TicketStatus.assigned);
      expect(assigned.hasBeenAssigned, isTrue);

      // Intentar cambiar prioridad ahora emite TicketsFailure preservando lastReadyState
      bloc.add(
        TicketPriorityUpdated(
          ticketId: created.id,
          priority: TicketPriority.low,
          admin: adm,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state, isA<TicketsFailure>());
      expect((bloc.state as TicketsFailure).lastReadyState, isNotNull);

      // Verifica línea de tiempo acumulada (created + priorityChanged + assigned)
      final events = await repo.watchTicketEvents(created.id).first;
      expect(events.length, 3);

      bloc.close();
    });

    test('búsqueda y filtros de estado/área filtran visibleTickets sin mutar lista base', () async {
      final repo = InMemoryTicketRepository(latency: Duration.zero);
      final bloc = TicketsBloc(repository: repo);

      bloc.add(const TicketsWatchRequested(adm));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(const TicketsSearchChanged('RCU-0005'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      var state = bloc.state as TicketsReady;
      expect(state.visibleTickets.length, 1);
      expect(state.visibleTickets.single.code, 'RCU-0005');

      bloc.add(const TicketsSearchChanged(''));
      bloc.add(const TicketsFiltersChanged(areaFilter: ServiceArea.network));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      state = bloc.state as TicketsReady;
      expect(
        state.visibleTickets.every((t) => t.area == ServiceArea.network),
        isTrue,
      );

      bloc.close();
    });
  });
}
