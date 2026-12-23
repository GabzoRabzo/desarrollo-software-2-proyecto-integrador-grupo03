import 'package:flutter/material.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';

/// Utilidades visuales y chips accesibles Material 3 para estado, prioridad y
/// área técnica de una incidencia RCU.
///
/// Combina siempre **ícono + etiqueta textual + color** para cumplir criterios
/// de accesibilidad (WCAG) sin depender únicamente del color.
abstract final class TicketVisuals {
  static IconData areaIcon(ServiceArea area) => switch (area) {
        ServiceArea.network => Icons.wifi_off_rounded,
        ServiceArea.cabling => Icons.settings_ethernet_rounded,
        ServiceArea.software => Icons.apps_rounded,
        ServiceArea.hardware => Icons.computer_rounded,
      };

  static Color areaAccent(ServiceArea area, ColorScheme scheme) =>
      switch (area) {
        ServiceArea.network => const Color(0xFF005B96),
        ServiceArea.cabling => const Color(0xFF7A1C24),
        ServiceArea.software => const Color(0xFF5B3A9E),
        ServiceArea.hardware => const Color(0xFF0F6B4E),
      };

  static IconData statusIcon(TicketStatus status) => switch (status) {
        TicketStatus.pending => Icons.schedule_rounded,
        TicketStatus.assigned => Icons.person_pin_circle_outlined,
        TicketStatus.inProgress => Icons.build_circle_outlined,
        TicketStatus.resolved => Icons.task_alt_rounded,
        TicketStatus.closed => Icons.lock_outline_rounded,
        TicketStatus.cancelled => Icons.cancel_outlined,
      };

  static Color statusColor(TicketStatus status, ColorScheme scheme) =>
      switch (status) {
        TicketStatus.pending => const Color(0xFFB45309),
        TicketStatus.assigned => const Color(0xFF1D4ED8),
        TicketStatus.inProgress => const Color(0xFF6D28D9),
        TicketStatus.resolved => const Color(0xFF047857),
        TicketStatus.closed => scheme.onSurfaceVariant,
        TicketStatus.cancelled => scheme.error,
      };

  static IconData priorityIcon(TicketPriority priority) => switch (priority) {
        TicketPriority.low => Icons.arrow_downward_rounded,
        TicketPriority.normal => Icons.remove_rounded,
        TicketPriority.high => Icons.arrow_upward_rounded,
        TicketPriority.critical => Icons.priority_high_rounded,
      };

  static Color priorityColor(TicketPriority priority, ColorScheme scheme) =>
      switch (priority) {
        TicketPriority.low => const Color(0xFF047857),
        TicketPriority.normal => const Color(0xFF1D4ED8),
        TicketPriority.high => const Color(0xFFC2410C),
        TicketPriority.critical => scheme.error,
      };

  /// Formatea un timestamp de forma compacta y legible (`23/12 14:30`).
  static String formatShortDate(DateTime dt) {
    final dd = dt.day.toString().padLeft(2, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$dd/$mm $hh:$min';
  }
}

/// Chip compacto y accesible que muestra el estado actual del ticket.
class TicketStatusChip extends StatelessWidget {
  const TicketStatusChip({
    super.key,
    required this.status,
    this.compact = false,
  });

  final TicketStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = TicketVisuals.statusColor(status, scheme);
    final label = s.statusLabel(status.name);

    return Semantics(
      label: 'Estado: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(TicketVisuals.statusIcon(status), size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip compacto y accesible para la prioridad del ticket.
class TicketPriorityChip extends StatelessWidget {
  const TicketPriorityChip({super.key, required this.priority});

  final TicketPriority priority;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = TicketVisuals.priorityColor(priority, scheme);
    final label = s.priorityLabel(priority.name);

    return Semantics(
      label: 'Prioridad: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(TicketVisuals.priorityIcon(priority), size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
