import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/upload_failure.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/uploaded_image.dart';
import 'package:rcu_movil_unsaac/features/media/domain/repositories/image_upload_repository.dart';

/// Estados sellados del proceso de subida de fotografías de evidencia.
sealed class PhotoUploadState extends Equatable {
  const PhotoUploadState();

  @override
  List<Object?> get props => [];
}

final class PhotoUploadInitial extends PhotoUploadState {
  const PhotoUploadInitial();
}

final class PhotoUploadInProgress extends PhotoUploadState {
  const PhotoUploadInProgress({required this.fileName});

  final String fileName;

  @override
  List<Object?> get props => [fileName];
}

final class PhotoUploadSuccess extends PhotoUploadState {
  const PhotoUploadSuccess(this.image);

  final UploadedImage image;

  @override
  List<Object?> get props => [image];
}

final class PhotoUploadFailure extends PhotoUploadState {
  const PhotoUploadFailure({
    required this.message,
    required this.reason,
  });

  final String message;
  final UploadFailureReason reason;

  @override
  List<Object?> get props => [message, reason];
}

/// Cubit que coordina la subida de imágenes y conserva los últimos bytes en
/// memoria para ofrecer reintento manual con un toque en caso de fallo de red.
class PhotoUploadCubit extends Cubit<PhotoUploadState> {
  PhotoUploadCubit({required this.repository})
      : super(const PhotoUploadInitial());

  final ImageUploadRepository repository;
  Uint8List? _lastBytes;
  String? _lastFileName;

  Future<void> upload({
    required Uint8List bytes,
    required String fileName,
  }) async {
    _lastBytes = bytes;
    _lastFileName = fileName;
    emit(PhotoUploadInProgress(fileName: fileName));
    try {
      final result = await repository.uploadImage(
        bytes: bytes,
        fileName: fileName,
      );
      emit(PhotoUploadSuccess(result));
    } on UploadException catch (e) {
      emit(PhotoUploadFailure(message: e.message, reason: e.reason));
    } catch (_) {
      emit(
        const PhotoUploadFailure(
          message: UploadMessages.unknown,
          reason: UploadFailureReason.unknown,
        ),
      );
    }
  }

  /// Reintenta subir la última fotografía seleccionada tras un fallo temporal.
  Future<void> retryLastUpload() async {
    final bytes = _lastBytes;
    final name = _lastFileName;
    if (bytes == null || name == null) return;
    await upload(bytes: bytes, fileName: name);
  }

  void reset() {
    _lastBytes = null;
    _lastFileName = null;
    emit(const PhotoUploadInitial());
  }
}
