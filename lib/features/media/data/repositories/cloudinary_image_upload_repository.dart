import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:rcu_movil_unsaac/core/config/api_config.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/upload_failure.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/uploaded_image.dart';
import 'package:rcu_movil_unsaac/features/media/domain/repositories/image_upload_repository.dart';

/// Implementación HTTP REST contra **Cloudinary** (plan gratuito sin tarjeta).
///
/// Aplica todas las buenas prácticas de la Guía 07:
/// - Construcción segura de [Uri] con parámetros inyectados por `--dart-define`.
/// - Validación local previa del tamaño máximo (5 MB).
/// - Timeout acotado (`ApiConfig.uploadTimeout`).
/// - Reintento automático acotado (máximo 1) únicamente ante errores transitorios.
/// - Cliente [http.Client] inyectable para pruebas deterministas con `MockClient`.
class CloudinaryImageUploadRepository implements ImageUploadRepository {
  CloudinaryImageUploadRepository({
    http.Client? client,
    String? cloudName,
    String? uploadPreset,
    String? folder,
    this.timeout = ApiConfig.uploadTimeout,
    this.maxRetries = ApiConfig.maxAutoRetries,
  })  : _client = client ?? http.Client(),
        _cloudName = (cloudName ?? ApiConfig.cloudinaryCloudName).trim(),
        _uploadPreset =
            (uploadPreset ?? ApiConfig.cloudinaryUploadPreset).trim(),
        _folder = (folder ?? ApiConfig.cloudinaryFolder).trim();

  final http.Client _client;
  final String _cloudName;
  final String _uploadPreset;
  final String _folder;
  final Duration timeout;
  final int maxRetries;

  /// Construye el endpoint HTTPS oficial de subida de imágenes de Cloudinary.
  Uri buildUploadUri() => Uri.https(
        'api.cloudinary.com',
        '/v1_1/$_cloudName/image/upload',
      );

  @override
  Future<UploadedImage> uploadImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (_cloudName.isEmpty || _uploadPreset.isEmpty) {
      throw const UploadException(
        reason: UploadFailureReason.notConfigured,
        message: UploadMessages.notConfigured,
      );
    }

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

    final uri = buildUploadUri();
    UploadException? lastError;

    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final request = http.MultipartRequest('POST', uri)
          ..fields['upload_preset'] = _uploadPreset
          ..fields['folder'] = _folder
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: fileName),
          );

        final streamed = await _client.send(request).timeout(timeout);
        final response = await http.Response.fromStream(streamed);
        return _parseResponse(response, fileName: fileName);
      } on UploadException catch (e) {
        lastError = e;
        if (!e.isTransient || attempt == maxRetries) {
          rethrow;
        }
      } on TimeoutException {
        lastError = const UploadException(
          reason: UploadFailureReason.timeout,
          message: UploadMessages.timeout,
        );
        if (attempt == maxRetries) throw lastError;
      } on SocketException {
        lastError = const UploadException(
          reason: UploadFailureReason.noConnection,
          message: UploadMessages.noConnection,
        );
        if (attempt == maxRetries) throw lastError;
      } on http.ClientException {
        lastError = const UploadException(
          reason: UploadFailureReason.noConnection,
          message: UploadMessages.noConnection,
        );
        if (attempt == maxRetries) throw lastError;
      } on FormatException {
        throw const UploadException(
          reason: UploadFailureReason.invalidFormat,
          message: UploadMessages.invalidFormat,
        );
      } catch (_) {
        throw const UploadException(
          reason: UploadFailureReason.unknown,
          message: UploadMessages.unknown,
        );
      }
    }

    throw lastError ??
        const UploadException(
          reason: UploadFailureReason.unknown,
          message: UploadMessages.unknown,
        );
  }

  UploadedImage _parseResponse(
    http.Response response, {
    required String fileName,
  }) {
    final code = response.statusCode;

    if (code >= 200 && code < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const UploadException(
          reason: UploadFailureReason.invalidFormat,
          message: UploadMessages.invalidFormat,
          statusCode: 200,
        );
      }
      final secureUrl = decoded['secure_url'];
      if (secureUrl is! String || secureUrl.isEmpty) {
        throw const UploadException(
          reason: UploadFailureReason.invalidFormat,
          message: UploadMessages.invalidFormat,
          statusCode: 200,
        );
      }
      return UploadedImage(
        url: secureUrl,
        fileName: fileName,
        publicId: decoded['public_id'] as String?,
        isLocalFallback: false,
      );
    }

    if (code == 401 || code == 403) {
      throw UploadException(
        reason: UploadFailureReason.unauthorized,
        message: UploadMessages.unauthorized,
        statusCode: code,
      );
    }

    if (code == 413) {
      throw const UploadException(
        reason: UploadFailureReason.payloadTooLarge,
        message: UploadMessages.payloadTooLarge,
        statusCode: 413,
      );
    }

    if (code >= 500 && code < 600) {
      throw UploadException(
        reason: UploadFailureReason.serverError,
        message: UploadMessages.serverError,
        statusCode: code,
      );
    }

    throw UploadException(
      reason: UploadFailureReason.unknown,
      message: '${UploadMessages.unknown} (HTTP $code)',
      statusCode: code,
    );
  }
}
