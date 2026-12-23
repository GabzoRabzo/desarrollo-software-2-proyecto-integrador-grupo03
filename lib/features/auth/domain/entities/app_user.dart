import 'package:equatable/equatable.dart';

/// Roles oficiales de acceso en RCU Móvil UNSAAC (Consigna: 3 roles = Deseable).
///
/// Cada rol determina qué pantallas puede ver en `GoRouter` y qué operaciones
/// autoriza Cloud Firestore mediante `firestore.rules`:
/// - [requester]: Docente, administrativo o estudiante que reporta incidencias.
/// - [technician]: Personal técnico de la RCU que atiende y cierra tickets.
/// - [admin]: Jefatura/Administrador RCU que supervisa, asigna, prioriza y analiza métricas.
enum UserRole {
  requester,
  technician,
  admin;

  /// Puede entrar a la bandeja técnica de tarjetas con foto y autoasignarse tickets.
  bool get isStaffOrAdmin => this == technician || this == admin;

  /// Puede reasignar técnicos, cambiar prioridad y ver métricas globales.
  bool get isAdmin => this == admin;

  /// Convierte el valor guardado en Firestore (`users/{uid}.role`) de forma segura.
  /// Por principio de mínimo privilegio, cualquier valor desconocido cae en [requester].
  static UserRole fromString(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'admin' || 'administrator' => UserRole.admin,
      'technician' || 'staff' || 'tecnico' => UserRole.technician,
      _ => UserRole.requester,
    };
  }
}

/// Entidad inmutable que representa al usuario autenticado en el dominio.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.role = UserRole.requester,
    this.office = 'UNSAAC - Cusco',
    this.assignedArea,
  });

  final String uid;
  final String email;
  final String displayName;
  final UserRole role;

  /// Pabellón, escuela u oficina desde la que reporta o trabaja el usuario.
  final String office;

  /// Área técnica asignada (solo relevante para [UserRole.technician], ej. `network`).
  final String? assignedArea;

  AppUser copyWith({
    String? displayName,
    UserRole? role,
    String? office,
    String? assignedArea,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      office: office ?? this.office,
      assignedArea: assignedArea ?? this.assignedArea,
    );
  }

  @override
  List<Object?> get props => [uid, email, displayName, role, office, assignedArea];
}
