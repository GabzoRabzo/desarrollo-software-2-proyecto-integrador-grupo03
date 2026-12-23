import 'dart:typed_data';
import 'package:rcu_movil_unsaac/features/media/domain/entities/uploaded_image.dart';

/// Contrato abstracto para la carga de fotografías de evidencia RCU.
///
/// Permite alternar limpiamente entre `CloudinaryImageUploadRepository` (REST real)
/// y `LocalFallbackImageUploadRepository` (modo local sin cuenta ni red).
abstract interface class ImageUploadRepository {
  Future<UploadedImage> uploadImage({
    required Uint8List bytes,
    required String fileName,
  });
}
