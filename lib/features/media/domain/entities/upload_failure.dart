import 'package:equatable/equatable.dart';

/// Taxonomía tipada de errores al subir fotografías de evidencia vía HTTP (Guía 07).
enum UploadFailureReason {
  noConnection,
  timeout,
  unauthorized,
  payloadTooLarge,
  invalidFormat,
  serverError,
  notConfigured,
  unknown,
}

/// Excepción de dominio que distingue errores transitorios (reintentables) de
/// errores definitivos (401, 403, archivo > 5 MB, JSON malformado).
class UploadException extends Equatable implements Exception {
  const UploadException({
    required this.reason,
    required this.message,
    this.statusCode,
  });

  final UploadFailureReason reason;
  final String message;
  final int? statusCode;

  /// Solo los fallos transitorios de red/servidor ameritan 1 reintento automático.
  bool get isTransient =>
      reason == UploadFailureReason.noConnection ||
      reason == UploadFailureReason.timeout ||
      reason == UploadFailureReason.serverError;

  @override
  List<Object?> get props => [reason, message, statusCode];
}

/// Mensajes claros en español para la interfaz de subida de fotografías.
abstract final class UploadMessages {
  static const String noConnection =
      'Sin conexión a Internet para subir la fotografía. Verifica tu red e inténtalo de nuevo.';
  static const String timeout =
      'La subida de la fotografía tardó demasiado (tiempo agotado).';
  static const String unauthorized =
      'Preset o credenciales de Cloudinary inválidas (HTTP 401/403). Revisa --dart-define.';
  static const String payloadTooLarge =
      'La fotografía supera el límite permitido de 5 MB.';
  static const String invalidFormat =
      'La respuesta del servicio de imágenes tiene un formato inválido.';
  static const String serverError =
      'El servicio de almacenamiento de imágenes presenta fallas temporales (5xx).';
  static const String notConfigured =
      'Cloudinary no está configurado. Define CLOUDINARY_CLOUD_NAME y CLOUDINARY_UPLOAD_PRESET.';
  static const String unknown =
      'No se pudo subir la fotografía. Intenta nuevamente.';
}
