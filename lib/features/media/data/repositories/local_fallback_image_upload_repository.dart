import 'dart:convert';
import 'dart:typed_data';
import 'package:rcu_movil_unsaac/core/config/api_config.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/upload_failure.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/uploaded_image.dart';
import 'package:rcu_movil_unsaac/features/media/domain/repositories/image_upload_repository.dart';

/// Repositorio local de respaldo usado automáticamente mientras no se hayan
/// inyectado `CLOUDINARY_CLOUD_NAME` y `CLOUDINARY_UPLOAD_PRESET`.
///
/// Valida igualmente el límite de 5 MB y devuelve un Data URI Base64 para que
/// la fotografía capturada con cámara o galería se previsualice al instante.
class LocalFallbackImageUploadRepository implements ImageUploadRepository {
  const LocalFallbackImageUploadRepository();

  @override
  Future<UploadedImage> uploadImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.isEmpty) {
      throw const UploadException(
        reason: UploadFailureReason.invalidFormat,
        message: 'La imagen seleccionada está vacía.',
      );
    }
    if (bytes.lengthInBytes > ApiConfig.maxImageSizeBytes) {
      throw const UploadException(
        reason: UploadFailureReason.payloadTooLarge,
        message: UploadMessages.payloadTooLarge,
        statusCode: 413,
      );
    }

    final lower = fileName.toLowerCase();
    final mime = lower.endsWith('.png') ? 'image/png' : 'image/jpeg';
    final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';

    return UploadedImage(
      url: dataUri,
      fileName: fileName,
      isLocalFallback: true,
    );
  }
}
