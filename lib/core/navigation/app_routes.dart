/// Rutas declarativas centralizadas de RCU Móvil UNSAAC (Guía 04).
///
/// Mantener todas las rutas y sus nombres como constantes evita errores de
/// tipeo en deep links, redirecciones de seguridad y pruebas de navegación.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String splashName = 'splash';

  static const String login = '/login';
  static const String loginName = 'login';

  static const String register = '/register';
  static const String registerName = 'register';

  /// Bandeja técnica visual tipo tarjetas con foto (solo Técnico y Admin).
  static const String ticketsBoard = '/tickets';
  static const String ticketsBoardName = 'tickets-board';

  /// Mis reportes e incidencias enviadas (Solicitante, Técnico y Admin).
  static const String myReports = '/my-tickets';
  static const String myReportsName = 'my-reports';

  /// Panel analítico de métricas y gráficas fl_chart (solo Técnico y Admin).
  static const String dashboard = '/dashboard';
  static const String dashboardName = 'dashboard';

  /// Perfil de usuario, selector de 3 idiomas (ES/QU/EN), tema y cierre de sesión.
  static const String profile = '/profile';
  static const String profileName = 'profile';

  /// Detalle de un ticket por ID / código QR (deep link).
  static const String ticketDetail = '/ticket/:id';
  static const String ticketDetailName = 'ticket-detail';

  /// Escáner QR de campo para abrir un ticket al instante.
  static const String scanQr = '/scan-qr';
  static const String scanQrName = 'scan-qr';

  /// Formulario de creación de nueva incidencia con fotografía.
  static const String createTicket = '/create-ticket';
  static const String createTicketName = 'create-ticket';
}
