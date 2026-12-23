import 'package:equatable/equatable.dart';

/// Áreas técnicas de atención de la Oficina de Red de Comunicaciones UNSAAC.
enum ServiceArea {
  network,
  cabling,
  software,
  hardware;

  static ServiceArea fromString(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'cabling' || 'cableado' => ServiceArea.cabling,
      'software' || 'office' => ServiceArea.software,
      'hardware' || 'mantenimiento' => ServiceArea.hardware,
      _ => ServiceArea.network,
    };
  }
}

/// Ciclo de estados real heredado del flujo RCU (máquina de estados finita).
///
/// Flujo principal:
/// `pending` -> `assigned` -> `inProgress` -> `resolved` -> `closed`
/// Cualquier estado no terminal puede pasar a `cancelled`.
/// Tanto `closed` como `cancelled` son **estados terminales inmutables**.
enum TicketStatus {
  pending,
  assigned,
  inProgress,
  resolved,
  closed,
  cancelled;

  /// Indica si el ticket finalizó definitivamente y no admite más cambios.
  bool get isTerminal => this == closed || this == cancelled;

  /// Indica si el ticket sigue abierto o en atención activa.
  bool get isActive => !isTerminal;

  static TicketStatus fromString(String? raw) {
    return switch (raw?.trim()) {
      'assigned' => TicketStatus.assigned,
      'inProgress' || 'in_progress' => TicketStatus.inProgress,
      'resolved' => TicketStatus.resolved,
      'closed' => TicketStatus.closed,
      'cancelled' => TicketStatus.cancelled,
      _ => TicketStatus.pending,
    };
  }
}

/// Niveles de prioridad de un ticket RCU.
///
/// Regla de negocio RCU: todo ticket nace con prioridad [normal]; solo el
/// administrador puede modificarla y únicamente antes de su primera asignación.
enum TicketPriority {
  low,
  normal,
  high,
  critical;

  static TicketPriority fromString(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'low' || 'baja' => TicketPriority.low,
      'high' || 'alta' => TicketPriority.high,
      'critical' || 'critica' || 'crítica' => TicketPriority.critical,
      _ => TicketPriority.normal,
    };
  }
}

/// Entidad inmutable que representa una incidencia técnica reportada a la RCU.
class Ticket extends Equatable {
  const Ticket({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.area,
    required this.location,
    required this.status,
    required this.priority,
    required this.requesterId,
    required this.requesterName,
    required this.createdAt,
    required this.updatedAt,
    this.photoUrl,
    this.solutionPhotoUrl,
    this.solution,
    this.assignedTechnicianId,
    this.assignedTechnicianName,
    this.hasBeenAssigned = false,
    this.resolvedAt,
    this.closedAt,
  });

  final String id;

  /// Código legible y escaneable por QR (ejemplo: `RCU-0001`).
  final String code;

  final String title;
  final String description;
  final ServiceArea area;

  /// Pabellón, aula, laboratorio u oficina dentro de la UNSAAC.
  final String location;

  final TicketStatus status;
  final TicketPriority priority;

  /// URL pública (Cloudinary) o ruta local de respaldo de la foto del problema.
  final String? photoUrl;

  /// URL o ruta opcional de la fotografía de evidencia de reparación al cerrar.
  final String? solutionPhotoUrl;

  /// Diagnóstico o solución técnica registrada (obligatoria para pasar a [TicketStatus.closed]).
  final String? solution;

  final String requesterId;
  final String requesterName;

  final String? assignedTechnicianId;
  final String? assignedTechnicianName;

  /// Marca histórica: una vez `true`, la prioridad queda bloqueada permanentemente.
  final bool hasBeenAssigned;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final DateTime? closedAt;

  /// True si el administrador todavía puede cambiar la prioridad del ticket.
  bool get canEditPriority => !status.isTerminal && !hasBeenAssigned;

  /// Tiempo total de atención hasta resolución o cierre (en horas), si aplica.
  double? get attentionHours {
    final end = resolvedAt ?? closedAt;
    if (end == null) return null;
    final diffMinutes = end.difference(createdAt).inMinutes;
    if (diffMinutes < 0) return 0;
    return diffMinutes / 60.0;
  }

  /// Copia inmutable preservando siempre [id] y [code].
  Ticket copyWith({
    String? title,
    String? description,
    ServiceArea? area,
    String? location,
    TicketStatus? status,
    TicketPriority? priority,
    String? photoUrl,
    String? solutionPhotoUrl,
    String? solution,
    String? assignedTechnicianId,
    String? assignedTechnicianName,
    bool? hasBeenAssigned,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? closedAt,
  }) {
    return Ticket(
      id: id,
      code: code,
      title: title ?? this.title,
      description: description ?? this.description,
      area: area ?? this.area,
      location: location ?? this.location,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      photoUrl: photoUrl ?? this.photoUrl,
      solutionPhotoUrl: solutionPhotoUrl ?? this.solutionPhotoUrl,
      solution: solution ?? this.solution,
      requesterId: requesterId,
      requesterName: requesterName,
      assignedTechnicianId: assignedTechnicianId ?? this.assignedTechnicianId,
      assignedTechnicianName:
          assignedTechnicianName ?? this.assignedTechnicianName,
      hasBeenAssigned: hasBeenAssigned ?? this.hasBeenAssigned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      closedAt: closedAt ?? this.closedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        title,
        description,
        area,
        location,
        status,
        priority,
        photoUrl,
        solutionPhotoUrl,
        solution,
        requesterId,
        requesterName,
        assignedTechnicianId,
        assignedTechnicianName,
        hasBeenAssigned,
        createdAt,
        updatedAt,
        resolvedAt,
        closedAt,
      ];
}
