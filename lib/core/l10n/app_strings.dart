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

  String get blockReadyPlaceholder => _t(
        es: 'Módulo conectado y listo para los Bloques 3–6.',
        qu: 'Kay raphi wakichisqaña kashan 3–6 llamk\'aykunapaq.',
        en: 'Module wired and ready for Blocks 3–6.',
      );
}
