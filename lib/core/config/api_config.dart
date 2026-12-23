/// Configuración externa de servicios REST inyectada en tiempo de compilación.
///
/// Siguiendo la Guía 07 y las buenas prácticas de OWASP MASVS (Guía 09),
/// las credenciales o parámetros de entorno NUNCA se escriben en duro en el
/// código fuente: se pasan mediante `--dart-define`.
///
/// Ejemplo de ejecución con Cloudinary habilitado:
/// ```bash
/// flutter run \
///   --dart-define=CLOUDINARY_CLOUD_NAME=tu_cloud_name \
///   --dart-define=CLOUDINARY_UPLOAD_PRESET=rcu_unsaac_unsigned
/// ```
abstract final class ApiConfig {
  /// Nombre de la nube en Cloudinary (cuenta gratuita, sin tarjeta).
  static const String cloudinaryCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: '',
  );

  /// Upload preset sin firma (*unsigned*) configurado en Cloudinary.
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: '',
  );

  /// Carpeta destino dentro de Cloudinary para organizar las evidencias RCU.
  static const String cloudinaryFolder = String.fromEnvironment(
    'CLOUDINARY_FOLDER',
    defaultValue: 'rcu_unsaac_tickets',
  );

  /// Indica si la integración real con Cloudinary está lista para usarse.
  /// Si es `false`, la app usa automáticamente un repositorio de respaldo local
  /// para no bloquear el desarrollo ni las demostraciones sin red.
  static bool get isCloudinaryConfigured =>
      cloudinaryCloudName.trim().isNotEmpty &&
      cloudinaryUploadPreset.trim().isNotEmpty;

  /// Tiempo máximo de espera por petición HTTP (evita bloqueos indefinidos).
  static const Duration uploadTimeout = Duration(seconds: 15);

  /// Reintentos automáticos permitidos exclusivamente ante fallos transitorios.
  static const int maxAutoRetries = 1;

  /// Tamaño máximo permitido por fotografía de evidencia (5 MB, regla RCU).
  static const int maxImageSizeBytes = 5 * 1024 * 1024;
}
