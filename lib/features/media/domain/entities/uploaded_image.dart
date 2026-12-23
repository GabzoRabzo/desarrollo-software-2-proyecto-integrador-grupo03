import 'package:equatable/equatable.dart';

/// Resultado inmutable de una fotografía subida a Cloudinary o respaldada localmente.
class UploadedImage extends Equatable {
  const UploadedImage({
    required this.url,
    required this.fileName,
    this.publicId,
    this.isLocalFallback = false,
  });

  /// URL HTTPS devuelta por Cloudinary (`secure_url`) o Data URI local de respaldo.
  final String url;
  final String fileName;
  final String? publicId;

  /// `true` cuando Cloudinary aún no está configurado por `--dart-define` y se usó
  /// el modo local de previsualización.
  final bool isLocalFallback;

  @override
  List<Object?> get props => [url, fileName, publicId, isLocalFallback];
}
