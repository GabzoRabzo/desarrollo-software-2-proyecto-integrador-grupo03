import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

/// Fotografía seleccionada desde la cámara o galería del dispositivo.
class PickedPhotoData {
  const PickedPhotoData({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

/// Servicio del dispositivo #1 (Consigna): captura de fotografías con cámara o
/// galería utilizando `image_picker`, redimensionando automáticamente para
/// mantener las evidencias ligeras y rápidas sobre redes móviles.
class DeviceImagePickerService {
  DeviceImagePickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedPhotoData?> pickFromCamera() => _pick(ImageSource.camera);

  Future<PickedPhotoData?> pickFromGallery() => _pick(ImageSource.gallery);

  Future<PickedPhotoData?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedPhotoData(bytes: bytes, fileName: file.name);
  }
}
