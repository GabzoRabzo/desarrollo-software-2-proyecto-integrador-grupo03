import 'dart:async';
import 'dart:typed_data';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rcu_movil_unsaac/core/config/api_config.dart';
import 'package:rcu_movil_unsaac/features/media/data/repositories/cloudinary_image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/data/repositories/local_fallback_image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/upload_failure.dart';
import 'package:rcu_movil_unsaac/features/media/domain/entities/uploaded_image.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/cubit/photo_upload_cubit.dart';

void main() {
  final sampleBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

  group('Bloque 4 — CloudinaryImageUploadRepository con MockClient', () {
    test('sube fotografía exitosamente (HTTP 200) y retorna secure_url', () async {
      late Uri capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          '{"secure_url":"https://res.cloudinary.com/demo/image/upload/v1/rcu_01.jpg","public_id":"rcu_01"}',
          200,
        );
      });

      final repo = CloudinaryImageUploadRepository(
        client: client,
        cloudName: 'demo',
        uploadPreset: 'rcu_unsigned',
      );

      final result = await repo.uploadImage(
        bytes: sampleBytes,
        fileName: 'switch.jpg',
      );

      expect(capturedUri.scheme, 'https');
      expect(capturedUri.host, 'api.cloudinary.com');
      expect(capturedUri.path, '/v1_1/demo/image/upload');
      expect(
        result.url,
        'https://res.cloudinary.com/demo/image/upload/v1/rcu_01.jpg',
      );
      expect(result.publicId, 'rcu_01');
      expect(result.isLocalFallback, isFalse);
    });

    test('reintenta 1 vez ante HTTP 500 y se recupera en el segundo intento', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        if (attempts == 1) return http.Response('Server Error', 500);
        return http.Response(
          '{"secure_url":"https://res.cloudinary.com/demo/image/upload/ok.jpg"}',
          200,
        );
      });

      final repo = CloudinaryImageUploadRepository(
        client: client,
        cloudName: 'demo',
        uploadPreset: 'rcu_unsigned',
        maxRetries: 1,
      );

      final res = await repo.uploadImage(bytes: sampleBytes, fileName: 'a.jpg');
      expect(attempts, 2);
      expect(res.url, contains('ok.jpg'));
    });

    test('HTTP 401 no se reintenta automáticamente (1 solo intento)', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        return http.Response('Unauthorized', 401);
      });

      final repo = CloudinaryImageUploadRepository(
        client: client,
        cloudName: 'demo',
        uploadPreset: 'preset_malo',
        maxRetries: 1,
      );

      await expectLater(
        () => repo.uploadImage(bytes: sampleBytes, fileName: 'a.jpg'),
        throwsA(
          isA<UploadException>().having(
            (e) => e.reason,
            'reason',
            UploadFailureReason.unauthorized,
          ),
        ),
      );
      expect(attempts, 1);
    });

    test('convierte TimeoutException en UploadFailureReason.timeout tras reintento', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        throw TimeoutException('Lento');
      });

      final repo = CloudinaryImageUploadRepository(
        client: client,
        cloudName: 'demo',
        uploadPreset: 'rcu_unsigned',
        maxRetries: 1,
      );

      await expectLater(
        () => repo.uploadImage(bytes: sampleBytes, fileName: 'a.jpg'),
        throwsA(
          isA<UploadException>().having(
            (e) => e.reason,
            'reason',
            UploadFailureReason.timeout,
          ),
        ),
      );
      expect(attempts, 2);
    });

    test('rechaza archivos mayores a 5 MB antes de invocar la red', () async {
      var networkCalled = false;
      final client = MockClient((_) async {
        networkCalled = true;
        return http.Response('{}', 200);
      });

      final repo = CloudinaryImageUploadRepository(
        client: client,
        cloudName: 'demo',
        uploadPreset: 'rcu_unsigned',
      );
      final hugeBytes = Uint8List(ApiConfig.maxImageSizeBytes + 1);

      await expectLater(
        () => repo.uploadImage(bytes: hugeBytes, fileName: 'gigante.jpg'),
        throwsA(
          isA<UploadException>().having(
            (e) => e.reason,
            'reason',
            UploadFailureReason.payloadTooLarge,
          ),
        ),
      );
      expect(networkCalled, isFalse);
    });

    test('LocalFallbackImageUploadRepository genera Data URI Base64 válido', () async {
      const fallback = LocalFallbackImageUploadRepository();
      final res = await fallback.uploadImage(
        bytes: sampleBytes,
        fileName: 'cable.png',
      );
      expect(res.isLocalFallback, isTrue);
      expect(res.url, startsWith('data:image/png;base64,'));
    });
  });

  group('Bloque 4 — PhotoUploadCubit', () {
    blocTest<PhotoUploadCubit, PhotoUploadState>(
      'sube con éxito y permite reintentar tras fallo transitorio',
      build: () {
        var failFirst = true;
        final repo = CloudinaryImageUploadRepository(
          cloudName: 'demo',
          uploadPreset: 'rcu',
          maxRetries: 0,
          client: MockClient((_) async {
            if (failFirst) {
              failFirst = false;
              return http.Response('Error', 503);
            }
            return http.Response(
              '{"secure_url":"https://res.cloudinary.com/demo/ok.jpg"}',
              200,
            );
          }),
        );
        return PhotoUploadCubit(repository: repo);
      },
      act: (cubit) async {
        await cubit.upload(bytes: sampleBytes, fileName: 'foto.jpg');
        await cubit.retryLastUpload();
      },
      expect: () => const [
        PhotoUploadInProgress(fileName: 'foto.jpg'),
        PhotoUploadFailure(
          message: UploadMessages.serverError,
          reason: UploadFailureReason.serverError,
        ),
        PhotoUploadInProgress(fileName: 'foto.jpg'),
        PhotoUploadSuccess(
          UploadedImage(
            url: 'https://res.cloudinary.com/demo/ok.jpg',
            fileName: 'foto.jpg',
            isLocalFallback: false,
          ),
        ),
      ],
    );
  });
}
