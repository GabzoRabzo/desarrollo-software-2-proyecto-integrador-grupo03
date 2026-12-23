import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:rcu_movil_unsaac/features/media/data/services/device_image_picker_service.dart';
import 'package:rcu_movil_unsaac/features/media/domain/repositories/image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/cubit/photo_upload_cubit.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/widgets/photo_picker_card.dart';
import 'package:rcu_movil_unsaac/features/qr/presentation/widgets/ticket_qr_card.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/repositories/ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_badges.dart';

/// Pantalla de detalle integral de una incidencia RCU (`/ticket/:id`).
///
/// Muestra:
/// - Evidencia fotográfica ampliable (`InteractiveViewer`),
/// - Metadatos completos, solución técnica y foto de reparación,
/// - Panel de acciones controlado por rol (autoasignación, transiciones con
///   solución obligatoria al cerrar, reasignación de técnico y prioridad con
///   bloqueo tras la primera asignación),
/// - Código QR escaneable ([TicketQrCard]),
/// - Línea de tiempo en tiempo real (`events`).
class TicketDetailPage extends StatelessWidget {
  const TicketDetailPage({
    super.key,
    required this.ticketIdOrCode,
  });

  final String ticketIdOrCode;

  /// Catálogo base de técnicos RCU disponibles para asignación por el Admin.
  static List<(String uid, String name)> get _rcuTechnicians => [
        (
          InMemoryAuthRepository.demoTechnician.uid,
          InMemoryAuthRepository.demoTechnician.displayName,
        ),
        ('demo-tech-002', 'Carlos Huamán · Técnico Cableado RCU'),
        ('demo-tech-003', 'Lucía Condori · Técnico Soporte TIC'),
      ];

  Ticket? _findTicket(List<Ticket> tickets) {
    final needle = ticketIdOrCode.trim().toLowerCase();
    for (final t in tickets) {
      if (t.id.toLowerCase() == needle || t.code.toLowerCase() == needle) {
        return t;
      }
    }
    return null;
  }

  void _openZoomPhoto(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: PhotoPickerCard.buildPhotoPreview(url, height: 420),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: IconButton.filled(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSolutionDialog(
    BuildContext context, {
    required Ticket ticket,
    required AppUser actor,
    required TicketStatus targetStatus,
  }) async {
    final s = AppStrings.read(context);
    final isClose = targetStatus == TicketStatus.closed;
    final ctrl = TextEditingController(text: ticket.solution ?? '');
    String? solutionPhotoUrl = ticket.solutionPhotoUrl;
    String? errorText;

    final result = await showDialog<({String solution, String? photoUrl})>(
      context: context,
      builder: (dialogContext) {
        return BlocProvider<PhotoUploadCubit>(
          create: (_) => PhotoUploadCubit(
            repository: context.read<ImageUploadRepository>(),
          ),
          child: StatefulBuilder(
            builder: (ctx, setLocalState) {
              return AlertDialog(
                title: Text(
                  isClose ? s.closeTicketButton : s.markResolvedButton,
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: ctrl,
                        minLines: 3,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: s.solutionRequiredLabel,
                          errorText: errorText,
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PhotoPickerCard(
                        pickerService: DeviceImagePickerService(),
                        title: 'Foto de reparación (opcional)',
                        onImageUploaded: (url) => solutionPhotoUrl = url,
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(s.cancel),
                  ),
                  FilledButton(
                    onPressed: () {
                      final text = ctrl.text.trim();
                      if (isClose && text.length < 5) {
                        setLocalState(
                          () => errorText =
                              'Ingresa al menos 5 caracteres de diagnóstico/solución.',
                        );
                        return;
                      }
                      Navigator.of(dialogContext).pop(
                        (solution: text, photoUrl: solutionPhotoUrl),
                      );
                    },
                    child: Text(
                      isClose ? s.closeTicketButton : s.markResolvedButton,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    if (result == null || !context.mounted) return;
    context.read<TicketsBloc>().add(
          TicketStatusUpdated(
            ticketId: ticket.id,
            nextStatus: targetStatus,
            actor: actor,
            solution: result.solution.isEmpty ? null : result.solution,
            solutionPhotoUrl: result.photoUrl,
          ),
        );
  }

  Future<void> _openCancelConfirm(
    BuildContext context, {
    required Ticket ticket,
    required AppUser actor,
  }) async {
    final s = AppStrings.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.cancelTicketButton),
        content: Text(
          '¿Confirmas cancelar ${ticket.code}? Esta acción es definitiva (estado terminal).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.cancelTicketButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<TicketsBloc>().add(
          TicketStatusUpdated(
            ticketId: ticket.id,
            nextStatus: TicketStatus.cancelled,
            actor: actor,
          ),
        );
  }

  Future<void> _openAdminAssignDialog(
    BuildContext context, {
    required Ticket ticket,
    required AppUser admin,
  }) async {
    final s = AppStrings.read(context);
    final selected = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(s.assignTechButton),
        children: [
          for (final tech in _rcuTechnicians)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(tech),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.engineering_outlined),
                ),
                title: Text(tech.$2),
                trailing: ticket.assignedTechnicianId == tech.$1
                    ? const Icon(Icons.check_circle_rounded)
                    : null,
              ),
            ),
        ],
      ),
    );

    if (selected == null || !context.mounted) return;
    context.read<TicketsBloc>().add(
          TicketTechnicianAssigned(
            ticketId: ticket.id,
            admin: admin,
            technicianId: selected.$1,
            technicianName: selected.$2,
          ),
        );
  }

  Future<void> _openPriorityDialog(
    BuildContext context, {
    required Ticket ticket,
    required AppUser admin,
  }) async {
    final s = AppStrings.read(context);
    final chosen = await showDialog<TicketPriority>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(s.changePriorityButton),
        children: [
          for (final p in TicketPriority.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(p),
              child: Row(
                children: [
                  TicketPriorityChip(priority: p),
                  const Spacer(),
                  if (ticket.priority == p) const Icon(Icons.check_rounded),
                ],
              ),
            ),
        ],
      ),
    );
    if (chosen == null || chosen == ticket.priority || !context.mounted) return;
    context.read<TicketsBloc>().add(
          TicketPriorityUpdated(
            ticketId: ticket.id,
            priority: chosen,
            admin: admin,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final authState = context.watch<AuthBloc>().state;
    final actor = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(title: Text(s.ticketDetailTitle)),
      body: BlocConsumer<TicketsBloc, TicketsState>(
        listener: (context, state) {
          if (state is TicketsFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          } else if (state is TicketsReady && state.feedbackMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.feedbackMessage!)),
            );
          }
        },
        builder: (context, state) {
          final ready = switch (state) {
            TicketsReady() => state,
            TicketsFailure(:final lastReadyState) => lastReadyState,
            _ => null,
          };

          if (ready == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final ticket = _findTicket(ready.tickets);
          if (ticket == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 56,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.ticketNotFound,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final canSelfAssign = actor != null &&
              actor.role.isStaffOrAdmin &&
              ticket.status == TicketStatus.pending &&
              ticket.assignedTechnicianId == null;

          final canAdvanceAsTechOrAdmin = actor != null &&
              !ticket.status.isTerminal &&
              (actor.role.isAdmin ||
                  (actor.role == UserRole.technician &&
                      ticket.assignedTechnicianId == actor.uid));

          final canCancel = actor != null &&
              !ticket.status.isTerminal &&
              (actor.role.isAdmin ||
                  (actor.role == UserRole.technician &&
                      ticket.assignedTechnicianId == actor.uid) ||
                  (actor.role == UserRole.requester &&
                      ticket.status == TicketStatus.pending &&
                      ticket.requesterId == actor.uid));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              if (ready.isSaving) const LinearProgressIndicator(minHeight: 3),
              // Evidencia fotográfica o cabecera visual del área
              if (ticket.photoUrl != null && ticket.photoUrl!.isNotEmpty)
                GestureDetector(
                  onTap: () => _openZoomPhoto(context, ticket.photoUrl!),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: PhotoPickerCard.buildPhotoPreview(
                          ticket.photoUrl!,
                          height: 210,
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.zoom_in_rounded,
                                  size: 16, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'Ampliar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: TicketVisuals.areaAccent(ticket.area, scheme)
                        .withValues(alpha: 0.12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        TicketVisuals.areaIcon(ticket.area),
                        size: 36,
                        color: TicketVisuals.areaAccent(ticket.area, scheme),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.areaLabel(ticket.area.name),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              ticket.location,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              // Código, estado, prioridad y título
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(
                      ticket.code,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  TicketStatusChip(status: ticket.status),
                  TicketPriorityChip(priority: ticket.priority),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ticket.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              // Descripción y metadatos
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.description,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Ubicación',
                        value: ticket.location,
                      ),
                      _InfoRow(
                        icon: Icons.category_outlined,
                        label: 'Área RCU',
                        value: s.areaLabel(ticket.area.name),
                      ),
                      _InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Reportado por',
                        value: ticket.requesterName,
                      ),
                      _InfoRow(
                        icon: Icons.engineering_outlined,
                        label: 'Técnico asignado',
                        value:
                            ticket.assignedTechnicianName ?? s.unassignedLabel,
                      ),
                      _InfoRow(
                        icon: Icons.access_time_rounded,
                        label: 'Creado',
                        value: TicketVisuals.formatShortDate(ticket.createdAt),
                      ),
                      if (ticket.attentionHours != null)
                        _InfoRow(
                          icon: Icons.timer_outlined,
                          label: 'Tiempo de atención',
                          value:
                              '${ticket.attentionHours!.toStringAsFixed(1)} h',
                        ),
                    ],
                  ),
                ),
              ),
              // Diagnóstico y solución técnica (si existe)
              if ((ticket.solution != null && ticket.solution!.isNotEmpty) ||
                  (ticket.solutionPhotoUrl != null &&
                      ticket.solutionPhotoUrl!.isNotEmpty)) ...[
                const SizedBox(height: 12),
                Card(
                  color: scheme.secondaryContainer.withValues(alpha: 0.45),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.verified_outlined,
                                color: scheme.secondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.solutionSectionTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (ticket.solution != null &&
                            ticket.solution!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(ticket.solution!),
                        ],
                        if (ticket.solutionPhotoUrl != null &&
                            ticket.solutionPhotoUrl!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () => _openZoomPhoto(
                              context,
                              ticket.solutionPhotoUrl!,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: PhotoPickerCard.buildPhotoPreview(
                                ticket.solutionPhotoUrl!,
                                height: 150,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              // Panel de acciones operativas según rol y estado
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.actionsSectionTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (ticket.status.isTerminal)
                        _BannerNote(
                          icon: Icons.lock_outline_rounded,
                          text: s.terminalStateHint,
                          color: scheme.onSurfaceVariant,
                        )
                      else ...[
                        if (canSelfAssign)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FilledButton.icon(
                              onPressed: () => context.read<TicketsBloc>().add(
                                    TicketSelfAssigned(
                                      ticketId: ticket.id,
                                      technician: actor,
                                    ),
                                  ),
                              icon: const Icon(Icons.pan_tool_alt_outlined),
                              label: Text(s.selfAssignButton),
                            ),
                          ),
                        if (canAdvanceAsTechOrAdmin &&
                            ticket.status == TicketStatus.assigned)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FilledButton.icon(
                              onPressed: () => context.read<TicketsBloc>().add(
                                    TicketStatusUpdated(
                                      ticketId: ticket.id,
                                      nextStatus: TicketStatus.inProgress,
                                      actor: actor,
                                    ),
                                  ),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(s.startProgressButton),
                            ),
                          ),
                        if (canAdvanceAsTechOrAdmin &&
                            ticket.status == TicketStatus.inProgress)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FilledButton.icon(
                              onPressed: () => _openSolutionDialog(
                                context,
                                ticket: ticket,
                                actor: actor,
                                targetStatus: TicketStatus.resolved,
                              ),
                              icon: const Icon(Icons.task_alt_rounded),
                              label: Text(s.markResolvedButton),
                            ),
                          ),
                        if (canAdvanceAsTechOrAdmin &&
                            ticket.status == TicketStatus.resolved)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FilledButton.icon(
                              onPressed: () => _openSolutionDialog(
                                context,
                                ticket: ticket,
                                actor: actor,
                                targetStatus: TicketStatus.closed,
                              ),
                              icon: const Icon(Icons.lock_outline_rounded),
                              label: Text(s.closeTicketButton),
                            ),
                          ),
                        if (actor != null && actor.role.isAdmin) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FilledButton.tonalIcon(
                              onPressed: () => _openAdminAssignDialog(
                                context,
                                ticket: ticket,
                                admin: actor,
                              ),
                              icon: const Icon(Icons.manage_accounts_outlined),
                              label: Text(s.assignTechButton),
                            ),
                          ),
                          if (ticket.canEditPriority)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: OutlinedButton.icon(
                                onPressed: () => _openPriorityDialog(
                                  context,
                                  ticket: ticket,
                                  admin: actor,
                                ),
                                icon: const Icon(Icons.flag_outlined),
                                label: Text(s.changePriorityButton),
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _BannerNote(
                                icon: Icons.lock_clock_outlined,
                                text: s.priorityLockedHint,
                                color: scheme.tertiary,
                              ),
                            ),
                        ],
                        if (canCancel)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.error,
                              side: BorderSide(color: scheme.error),
                            ),
                            onPressed: () => _openCancelConfirm(
                              context,
                              ticket: ticket,
                              actor: actor,
                            ),
                            icon: const Icon(Icons.cancel_outlined),
                            label: Text(s.cancelTicketButton),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Código QR de seguimiento del ticket
              TicketQrCard(ticketId: ticket.id, ticketCode: ticket.code),
              const SizedBox(height: 14),
              // Línea de tiempo en tiempo real (auditoría)
              Text(
                s.auditTimelineTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<TicketEvent>>(
                stream:
                    context.read<TicketRepository>().watchTicketEvents(ticket.id),
                builder: (context, snapshot) {
                  final events = snapshot.data ?? const <TicketEvent>[];
                  if (events.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          'Sin eventos registrados aún.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          for (var i = 0; i < events.length; i++) ...[
                            _TimelineEventRow(event: events[i]),
                            if (i < events.length - 1)
                              const Divider(height: 16),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: scheme.primary),
          const SizedBox(width: 8),
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerNote extends StatelessWidget {
  const _BannerNote({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineEventRow extends StatelessWidget {
  const _TimelineEventRow({required this.event});

  final TicketEvent event;

  IconData _iconFor(TicketEventType type) => switch (type) {
        TicketEventType.created => Icons.add_circle_outline_rounded,
        TicketEventType.assigned => Icons.person_add_alt_1_outlined,
        TicketEventType.reassigned => Icons.swap_horiz_rounded,
        TicketEventType.statusChanged => Icons.sync_alt_rounded,
        TicketEventType.priorityChanged => Icons.flag_outlined,
        TicketEventType.closed => Icons.lock_outline_rounded,
        TicketEventType.cancelled => Icons.cancel_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: scheme.primaryContainer,
          child: Icon(_iconFor(event.type), size: 16, color: scheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      event.actorName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    TicketVisuals.formatShortDate(event.createdAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (event.fromStatus != null && event.toStatus != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '${s.statusLabel(event.fromStatus!.name)} → ${s.statusLabel(event.toStatus!.name)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (event.note != null && event.note!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    event.note!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
