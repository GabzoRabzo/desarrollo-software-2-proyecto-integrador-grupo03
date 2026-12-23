import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';
import 'package:rcu_movil_unsaac/core/l10n/locale_cubit.dart';

/// Diccionario trilingüe centralizado (Español, Quechua cusqueño e Inglés).
///
/// Se implementa como clase tipada sin generación de código externa para que
/// sea 100 % compatible con Quechua (`qu`), fácil de probar en tests unitarios
/// y sencilla de explicar durante la sustentación.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  /// Atajo reactivo desde cualquier widget dentro del árbol con [LocaleCubit].
  static AppStrings of(BuildContext context) {
    final lang = context.watch<LocaleCubit?>()?.state ?? AppLanguage.es;
    return AppStrings(lang);
  }

  /// Lectura puntual sin suscripción para callbacks (`onPressed`, diálogos, etc.).
  static AppStrings read(BuildContext context) {
    final lang = context.read<LocaleCubit?>()?.state ?? AppLanguage.es;
    return AppStrings(lang);
  }

  /// Helper interno que selecciona el texto correspondiente al idioma activo.
  String _t({required String es, required String qu, required String en}) {
    return switch (language) {
      AppLanguage.es => es,
      AppLanguage.qu => qu,
      AppLanguage.en => en,
    };
  }

  // --- Identidad y general ---
  String get appTitle => 'RCU Móvil UNSAAC';

  String get appSubtitle => _t(
        es: 'Red de Comunicaciones UNSAAC · Gestión de Incidencias',
        qu: 'UNSAAC Willanakuy Llikan · Sasachakuykuna Kamachiy',
        en: 'UNSAAC Communications Network · Incident Management',
      );

  String get odsBadge => _t(
        es: 'ODS 9 · Infraestructura TIC Resiliente',
        qu: 'ODS 9 · Allin Llikakuna Kamachiy',
        en: 'SDG 9 · Resilient ICT Infrastructure',
      );

  // --- Navegación (Shell de 4 pestañas) ---
  String get navFeed => _t(es: 'Bandeja', qu: 'Llikapi', en: 'Board');
  String get navMyReports => _t(es: 'Reportes', qu: 'Willakuy', en: 'Reports');
  String get navDashboard => _t(es: 'Panel', qu: 'Qhawana', en: 'Dashboard');
  String get navProfile => _t(es: 'Perfil', qu: 'Riqsichiy', en: 'Profile');

  // --- Autenticación ---
  String get loginTitle => _t(
        es: 'Iniciar sesión',
        qu: 'Yaykuy',
        en: 'Sign in',
      );

  String get loginSubtitle => _t(
        es: 'Ingresa con tu cuenta institucional UNSAAC',
        qu: 'UNSAAC chaskiykiwan yaykuy',
        en: 'Sign in with your UNSAAC account',
      );

  String get registerTitle => _t(
        es: 'Crear cuenta',
        qu: 'Musuq yupayta kamay',
        en: 'Create account',
      );

  String get registerSubtitle => _t(
        es: 'Regístrate para reportar incidencias a la RCU',
        qu: 'RCUman sasachakuyta willanaykipaq qillqakuy',
        en: 'Register to report incidents to RCU',
      );

  String get emailLabel => _t(
        es: 'Correo institucional',
        qu: 'Chaski (Correo)',
        en: 'Institutional email',
      );

  String get passwordLabel => _t(
        es: 'Contraseña',
        qu: 'Pakasqa simi',
        en: 'Password',
      );

  String get confirmPasswordLabel => _t(
        es: 'Confirmar contraseña',
        qu: 'Pakasqa simita takyachiy',
        en: 'Confirm password',
      );

  String get fullNameLabel => _t(
        es: 'Nombre completo',
        qu: 'Hunt\'asqa suti',
        en: 'Full name',
      );

  String get officeLabel => _t(
        es: 'Pabellón / Oficina o Escuela',
        qu: 'Wasi / Oficina utaq Yachaywasi',
        en: 'Building / Office or School',
      );

  String get forgotPassword => _t(
        es: '¿Olvidaste tu contraseña?',
        qu: '¿Pakasqa simiykita qunqarqankichu?',
        en: 'Forgot your password?',
      );

  String get resetPasswordTitle => _t(
        es: 'Recuperar contraseña',
        qu: 'Pakasqa simita kutichiy',
        en: 'Reset password',
      );

  String get resetPasswordSent => _t(
        es: 'Se envió un enlace de recuperación a tu correo.',
        qu: 'Pakasqa simita kutichinapaq chaskiykiman apachisqa.',
        en: 'A password recovery link was sent to your email.',
      );

  String get noAccountPrompt => _t(
        es: '¿No tienes cuenta?',
        qu: '¿Manachu yupayniyki kan?',
        en: 'Don\'t have an account?',
      );

  String get registerAction => _t(
        es: 'Regístrate aquí',
        qu: 'Kaypi qillqakuy',
        en: 'Sign up here',
      );

  String get haveAccountPrompt => _t(
        es: '¿Ya tienes una cuenta?',
        qu: '¿Ñachu yupayniyki kan?',
        en: 'Already have an account?',
      );

  String get signOut => _t(
        es: 'Cerrar sesión',
        qu: 'Lluqsiy',
        en: 'Sign out',
      );

  String get signOutConfirmTitle => _t(
        es: '¿Cerrar sesión?',
        qu: '¿Lluqsiyta munankichu?',
        en: 'Sign out?',
      );

  String get signOutConfirmBody => _t(
        es: 'Tendrás que volver a ingresar tus credenciales para acceder.',
        qu: 'Wakmanta yaykunaykipaq chaskiykita churanayki kanqa.',
        en: 'You will need to enter your credentials again to access.',
      );

  String get demoAccountsTitle => _t(
        es: 'Cuentas de prueba rápida (Modo local)',
        qu: 'Yachapayanapaq yupaykuna (Local)',
        en: 'Quick demo accounts (Local mode)',
      );

  // --- Roles del sistema (3 roles) ---
  String roleLabel(String roleName) => switch (roleName) {
        'admin' => _t(
            es: 'Administrador RCU',
            qu: 'RCU Kamachiq',
            en: 'RCU Administrator',
          ),
        'technician' => _t(
            es: 'Técnico RCU',
            qu: 'RCU Allichaq',
            en: 'RCU Technician',
          ),
        _ => _t(
            es: 'Solicitante UNSAAC',
            qu: 'UNSAAC Mañakuq',
            en: 'UNSAAC Requester',
          ),
      };

  // --- Estados del ticket (Bloques 3–6) ---
  String statusLabel(String statusName) => switch (statusName) {
        'pending' => _t(es: 'Pendiente', qu: 'Suyashaq', en: 'Pending'),
        'assigned' => _t(es: 'Asignado', qu: 'Qusqa', en: 'Assigned'),
        'inProgress' => _t(es: 'En progreso', qu: 'Rurakushaq', en: 'In progress'),
        'resolved' => _t(es: 'Resuelto', qu: 'Allichasqa', en: 'Resolved'),
        'closed' => _t(es: 'Cerrado', qu: 'Wichq\'asqa', en: 'Closed'),
        'cancelled' => _t(es: 'Cancelado', qu: 'Chinkachisqa', en: 'Cancelled'),
        _ => statusName,
      };

  // --- Áreas de servicio RCU (Bloques 3–6) ---
  String areaLabel(String areaName) => switch (areaName) {
        'network' => _t(
            es: 'Internet y Red',
            qu: 'Internet hinaspa Llika',
            en: 'Internet & Network',
          ),
        'cabling' => _t(
            es: 'Switch y Cableado',
            qu: 'Switch hinaspa Waskha',
            en: 'Switches & Cabling',
          ),
        'software' => _t(
            es: 'Office y Activación',
            qu: 'Office hinaspa Kichariy',
            en: 'Office & Activation',
          ),
        'hardware' => _t(
            es: 'Mantenimiento PC',
            qu: 'Antañiqiq Allichay',
            en: 'PC Maintenance',
          ),
        _ => areaName,
      };

  // --- Perfil, Tema e Idioma ---
  String get profileTitle => _t(
        es: 'Perfil y Ajustes',
        qu: 'Riqsichiy hinaspa Allichay',
        en: 'Profile & Settings',
      );

  String get languageSectionTitle => _t(
        es: 'Idioma de la aplicación',
        qu: 'Apppa simin',
        en: 'Application language',
      );

  String get themeSectionTitle => _t(
        es: 'Apariencia y tema',
        qu: 'Rikch\'aynin',
        en: 'Appearance & theme',
      );

  String get themeLight => _t(es: 'Claro', qu: 'K\'anchaq', en: 'Light');
  String get themeDark => _t(es: 'Oscuro', qu: 'Tutayaq', en: 'Dark');
  String get themeSystem => _t(es: 'Sistema', qu: 'Llikap', en: 'System');

  String get rolePermissionsTitle => _t(
        es: 'Permisos activos del rol',
        qu: 'Llamk\'ayniykipa atiyninkuna',
        en: 'Active role permissions',
      );

  // --- Validaciones ---
  String get errEmailRequired => _t(
        es: 'Ingresa tu correo institucional.',
        qu: 'Chaskiykita qillqay.',
        en: 'Enter your institutional email.',
      );

  String get errEmailInvalid => _t(
        es: 'Formato de correo inválido.',
        qu: 'Chaski mana allinchu.',
        en: 'Invalid email format.',
      );

  String get errPasswordShort => _t(
        es: 'La contraseña debe tener al menos 6 caracteres.',
        qu: 'Pakasqa simi 6 qillqamanta aswan kanan.',
        en: 'Password must be at least 6 characters.',
      );

  String get errPasswordMismatch => _t(
        es: 'Las contraseñas no coinciden.',
        qu: 'Pakasqa simikuna mana kikinchu.',
        en: 'Passwords do not match.',
      );

  String get errNameShort => _t(
        es: 'Ingresa tu nombre completo (mín. 3 caracteres).',
        qu: 'Hunt\'asqa sutiykita qillqay.',
        en: 'Enter your full name (min. 3 characters).',
      );

  String get errOfficeRequired => _t(
        es: 'Indica tu pabellón, oficina o escuela.',
        qu: 'Wasiykita utaq oficinaykita qillqay.',
        en: 'Enter your building, office, or school.',
      );

  // --- Botones y páginas base ---
  String get cancel => _t(es: 'Cancelar', qu: 'Ama', en: 'Cancel');
  String get send => _t(es: 'Enviar', qu: 'Apachiy', en: 'Send');
  String get retry => _t(es: 'Reintentar', qu: 'Wakmanta', en: 'Retry');
  String get backHome => _t(
        es: 'Volver al inicio',
        qu: 'Qallariyman kutiy',
        en: 'Back to home',
      );

  String get routeNotFoundTitle => _t(
        es: 'Ruta no encontrada',
        qu: 'Ñan mana tarisqachu',
        en: 'Page not found',
      );

  String get routeNotFoundBody => _t(
        es: 'La pantalla solicitada no existe o fue movida.',
        qu: 'Mañakusqayki raphi mana kanchu.',
        en: 'The requested screen does not exist or was moved.',
      );

  String get restrictedTitle => _t(
        es: 'Acceso restringido por rol',
        qu: 'Mana yaykunaykipaqchu',
        en: 'Role-restricted access',
      );

  String get restrictedBody => _t(
        es: 'Esta sección está disponible solo para personal Técnico o Administrador de la RCU.',
        qu: 'Kayqa RCU allichaqkunapaq hinaspa kamachiqkunapaqlla.',
        en: 'This section is available only to RCU Technicians or Administrators.',
      );

  // --- Prioridades del ticket (Bloques 3–6) ---
  String priorityLabel(String priorityName) => switch (priorityName) {
        'low' => _t(es: 'Baja', qu: 'Pisi', en: 'Low'),
        'high' => _t(es: 'Alta', qu: 'Hatun', en: 'High'),
        'critical' => _t(es: 'Crítica', qu: 'Ancha utqay', en: 'Critical'),
        _ => _t(es: 'Normal', qu: 'Chawpi', en: 'Normal'),
      };

  // --- Bandeja, Mis Reportes, Formulario y Detalle (Bloque 5) ---
  String get boardSubtitle => _t(
        es: 'Incidencias técnicas activas en la UNSAAC',
        qu: 'UNSAACpi kunan sasachakuykuna',
        en: 'Active technical incidents at UNSAAC',
      );

  String get myReportsSubtitle => _t(
        es: 'Seguimiento de tus incidencias enviadas a la RCU',
        qu: 'RCUman apachisqayki willakuykuna qhaway',
        en: 'Track incidents you reported to RCU',
      );

  String get searchTicketsHint => _t(
        es: 'Buscar por código, título o pabellón...',
        qu: 'Maskhay código, suti utaq wasiwan...',
        en: 'Search by code, title, or building...',
      );

  String get filterAll => _t(es: 'Todos', qu: 'Llapan', en: 'All');
  String get clearFilters => _t(
        es: 'Limpiar filtros',
        qu: 'Maskhayta pichay',
        en: 'Clear filters',
      );

  String get newReportAction => _t(
        es: 'Nuevo reporte',
        qu: 'Musuq willakuy',
        en: 'New report',
      );

  String get scanQrTooltip => _t(
        es: 'Escanear código QR',
        qu: 'QR qhaway',
        en: 'Scan QR code',
      );

  String get tabMyCreated => _t(
        es: 'Mis reportes',
        qu: 'Willakuyniykuna',
        en: 'My reports',
      );

  String get tabAssignedToMe => _t(
        es: 'Asignados a mí',
        qu: 'Ñuqaman qusqa',
        en: 'Assigned to me',
      );

  String get unassignedLabel => _t(
        es: 'Sin asignar',
        qu: 'Mana qusqachu',
        en: 'Unassigned',
      );

  String get emptyTicketsTitle => _t(
        es: 'No hay incidencias para mostrar',
        qu: 'Mana sasachakuykuna kanchu',
        en: 'No incidents to show',
      );

  String get emptyTicketsBody => _t(
        es: 'Prueba ajustar los filtros o registra un nuevo reporte técnico con foto.',
        qu: 'Maskhayta huknichay utaq musuq willakuyta rikch\'aywan qillqay.',
        en: 'Try adjusting your filters or submit a new technical report with a photo.',
      );

  String get createTicketTitle => _t(
        es: 'Reportar incidencia RCU',
        qu: 'RCUman sasachakuy willay',
        en: 'Report RCU incident',
      );

  String get ticketTitleLabel => _t(
        es: 'Título breve del problema',
        qu: 'Sasachakuypa sutin',
        en: 'Short incident title',
      );

  String get ticketAreaLabel => _t(
        es: 'Área de servicio RCU',
        qu: 'RCU yanapakuy t\'aqa',
        en: 'RCU service area',
      );

  String get ticketLocationLabel => _t(
        es: 'Ubicación exacta (Pabellón / Aula / Oficina)',
        qu: 'Maypi kashan (Wasi / Yachaywasi / Oficina)',
        en: 'Exact location (Building / Room / Office)',
      );

  String get ticketDescriptionLabel => _t(
        es: 'Descripción detallada del incidente',
        qu: 'Sasachakuymanta allin willakuy',
        en: 'Detailed incident description',
      );

  String get submitReportButton => _t(
        es: 'Publicar incidencia',
        qu: 'Willakuyta apachiy',
        en: 'Submit incident',
      );

  String get ticketDetailTitle => _t(
        es: 'Detalle de Incidencia',
        qu: 'Sasachakuymanta qhaway',
        en: 'Incident Detail',
      );

  String get ticketNotFound => _t(
        es: 'No se encontró el ticket solicitado.',
        qu: 'Mañakusqayki ticket mana tarisqachu.',
        en: 'The requested ticket was not found.',
      );

  String get auditTimelineTitle => _t(
        es: 'Línea de tiempo y auditoría',
        qu: 'Imakuna rurasqa qillqa',
        en: 'Audit timeline',
      );

  String get actionsSectionTitle => _t(
        es: 'Acciones operativas',
        qu: 'Ruraykuna',
        en: 'Workflow actions',
      );

  String get selfAssignButton => _t(
        es: 'Tomar ticket (Autoasignarme)',
        qu: 'Kay ticketa hap\'iy',
        en: 'Take ticket (Self-assign)',
      );

  String get startProgressButton => _t(
        es: 'Iniciar atención',
        qu: 'Allichayta qallariy',
        en: 'Start work',
      );

  String get markResolvedButton => _t(
        es: 'Marcar como resuelto',
        qu: 'Allichasqaña churay',
        en: 'Mark as resolved',
      );

  String get closeTicketButton => _t(
        es: 'Cerrar ticket',
        qu: 'Ticketa wichq\'ay',
        en: 'Close ticket',
      );

  String get cancelTicketButton => _t(
        es: 'Cancelar ticket',
        qu: 'Ticketa chinkachiy',
        en: 'Cancel ticket',
      );

  String get assignTechButton => _t(
        es: 'Asignar / Reasignar técnico',
        qu: 'Allichaqta churay',
        en: 'Assign / Reassign technician',
      );

  String get changePriorityButton => _t(
        es: 'Cambiar prioridad',
        qu: 'Ñawpaqman churayta huknichay',
        en: 'Change priority',
      );

  String get priorityLockedHint => _t(
        es: 'Prioridad bloqueada: la regla RCU impide modificarla tras la primera asignación.',
        qu: 'Ñawpaqman churay wichq\'asqa: huk allichaq qusqaña kasqanrayku.',
        en: 'Priority locked: RCU rule prevents changes after the first assignment.',
      );

  String get terminalStateHint => _t(
        es: 'Estado terminal inmutable: este ticket ya finalizó y conserva su historial intacto.',
        qu: 'Tukusqa ticket: manañam huknichayta atikunchu.',
        en: 'Immutable terminal state: this ticket is finalized and cannot be edited.',
      );

  String get solutionSectionTitle => _t(
        es: 'Diagnóstico y solución técnica',
        qu: 'Imayna allichasqa willakuy',
        en: 'Technical diagnosis & solution',
      );

  String get solutionRequiredLabel => _t(
        es: 'Describe la solución aplicada (obligatorio, mín. 5 caracteres)',
        qu: 'Imayna allichasqaykita qillqay (5 qillqamanta aswan)',
        en: 'Describe the applied solution (required, min. 5 chars)',
      );

  // --- Panel Analítico fl_chart y CSV sin PII (Bloque 6) ---
  String get dashboardSubtitle => _t(
        es: 'Indicadores ODS 9, gráficas RCU y exportación anónima',
        qu: 'ODS 9 yupaykuna, RCU siq\'ikuna hinaspa CSV',
        en: 'SDG 9 metrics, RCU charts, and anonymized export',
      );

  String get periodLast7Days => _t(es: '7 días', qu: '7 p\'unchay', en: '7 days');
  String get periodLast30Days => _t(es: '30 días', qu: '30 p\'unchay', en: '30 days');
  String get periodAllTime => _t(es: 'Todo', qu: 'Llapan', en: 'All');

  String get kpiTotal => _t(es: 'Total tickets', qu: 'Llapan tickets', en: 'Total tickets');
  String get kpiOpen => _t(es: 'En atención', qu: 'Kichasqa', en: 'Active');
  String get kpiResolved => _t(es: 'Resueltos', qu: 'Allichasqa', en: 'Resolved');
  String get kpiAvgHours => _t(es: 'Promedio (h)', qu: 'Chawpi pacha', en: 'Avg time (h)');

  String get chartByAreaTitle => _t(
        es: 'Distribución por área técnica RCU',
        qu: 'RCU t\'aqakunaman rakisqa',
        en: 'Distribution by RCU service area',
      );

  String get chartMonthlyTitle => _t(
        es: 'Incidencias creadas vs. atendidas por mes',
        qu: 'Killapi chaskisqa vs. allichasqa',
        en: 'Created vs. resolved incidents per month',
      );

  String get chartCumulativeTitle => _t(
        es: 'Cierres acumulados (tendencia ODS 9)',
        qu: 'Huñusqa allichasqa (ODS 9)',
        en: 'Cumulative closures (SDG 9 trend)',
      );

  String get chartCreatedSeries => _t(es: 'Creados', qu: 'Kamasqa', en: 'Created');
  String get chartClosedSeries => _t(es: 'Atendidos', qu: 'Allichasqa', en: 'Resolved');

  String get exportCsvAction => _t(
        es: 'Exportar CSV',
        qu: 'CSV hurquy',
        en: 'Export CSV',
      );

  String get csvPreviewTitle => _t(
        es: 'Exportación CSV sin datos personales (sin PII)',
        qu: 'CSV qillqa mana runa sutiyuq',
        en: 'Anonymized CSV export (no PII)',
      );

  String get csvNoPiiNotice => _t(
        es: 'Privacidad garantizada: el archivo omite nombres, correos e identificadores personales.',
        qu: 'Waqaychasqa willakuy: mana sutikunata nitaq chaskikunata churanchu.',
        en: 'Privacy guaranteed: names, emails, and user IDs are excluded from export.',
      );

  String get copyCsvAction => _t(
        es: 'Copiar CSV',
        qu: 'CSV kikinchay',
        en: 'Copy CSV',
      );

  String get csvCopiedFeedback => _t(
        es: 'CSV anónimo copiado al portapapeles.',
        qu: 'CSV kikinchasqaña.',
        en: 'Anonymized CSV copied to clipboard.',
      );
}
