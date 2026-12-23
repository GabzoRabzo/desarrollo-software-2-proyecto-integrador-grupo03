import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/features/media/data/services/device_image_picker_service.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/cubit/photo_upload_cubit.dart';

/// Tarjeta reutilizable de captura/selección y subida de evidencias fotográficas.
///
/// Muestra la imagen cargada (tanto URL HTTPS de Cloudinary como respaldo local
/// `data:image/...;base64,...`), progreso de subida y botón «Reintentar» en caso
/// de error transitorio de red.
class PhotoPickerCard extends StatelessWidget {
  const PhotoPickerCard({
    super.key,
    required this.pickerService,
    this.title = 'Fotografía de evidencia (opcional)',
    this.onImageUploaded,
  });

  final DeviceImagePickerService pickerService;
  final String title;
  final ValueChanged<String>? onImageUploaded;

  Future<void> _pick(BuildContext context, {required bool fromCamera}) async {
    final cubit = context.read<PhotoUploadCubit>();
    final picked = fromCamera
        ? await pickerService.pickFromCamera()
        : await pickerService.pickFromGallery();
    if (picked == null) return;
    await cubit.upload(bytes: picked.bytes, fileName: picked.fileName);
  }

  /// Renderiza una URL HTTPS o una imagen Data URI local de respaldo.
  static Widget buildPhotoPreview(String url, {double height = 160}) {
    if (url.startsWith('data:image')) {
      final commaIdx = url.indexOf(',');
      if (commaIdx != -1) {
        try {
          final Uint8List decoded = base64Decode(url.substring(commaIdx + 1));
          return Image.memory(
            decoded,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
          );
        } catch (_) {
          // Si fallara la decodificación, muestra ícono de respaldo
        }
      }
    }

    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        height: height,
        color: Colors.black12,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, size: 40),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocConsumer<PhotoUploadCubit, PhotoUploadState>(
      listener: (context, state) {
        if (state is PhotoUploadSuccess && onImageUploaded != null) {
          onImageUploaded!(state.image.url);
        }
      },
      builder: (context, state) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (state is PhotoUploadInProgress) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  Text(
                    'Subiendo ${state.fileName}...',
                    style: theme.textTheme.bodySmall,
                  ),
                ] else if (state is PhotoUploadSuccess) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: buildPhotoPreview(state.image.url),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        state.image.isLocalFallback
                            ? Icons.offline_pin_outlined
                            : Icons.cloud_done_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          state.image.isLocalFallback
                              ? 'Foto lista (modo local sin Cloudinary)'
                              : 'Subida a Cloudinary correctamente',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<PhotoUploadCubit>().reset(),
                        child: const Text('Quitar'),
                      ),
                    ],
                  ),
                ] else if (state is PhotoUploadFailure) ...[
                  Row(
                    children: [
                      Icon(Icons.cloud_off_rounded, color: scheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.message,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () =>
                          context.read<PhotoUploadCubit>().retryLastUpload(),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Reintentar'),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: state is PhotoUploadInProgress
                            ? null
                            : () => _pick(context, fromCamera: true),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Cámara'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state is PhotoUploadInProgress
                            ? null
                            : () => _pick(context, fromCamera: false),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galería'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
