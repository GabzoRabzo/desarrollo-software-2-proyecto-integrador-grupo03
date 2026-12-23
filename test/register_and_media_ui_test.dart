import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/app.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_router.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/media/data/repositories/local_fallback_image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/data/services/device_image_picker_service.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/cubit/photo_upload_cubit.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/widgets/photo_picker_card.dart';
import 'package:rcu_movil_unsaac/features/splash/presentation/pages/splash_page.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/pages/my_reports_page.dart';

class _FakePickerService extends DeviceImagePickerService {
  _FakePickerService(this.fakeFile);
  final PickedPhotoData? fakeFile;

  @override
  Future<PickedPhotoData?> pickFromGallery() async => fakeFile;

  @override
  Future<PickedPhotoData?> pickFromCamera() async => fakeFile;
}

void main() {
  group('Bloque 7 — Cobertura de RegisterPage, SplashPage y PhotoPickerCard', () {
    testWidgets('SplashPage renderiza identidad institucional UNSAAC', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: SplashPage()),
      );
      expect(find.text('RCU Móvil UNSAAC'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('RegisterPage valida campos y registra un nuevo solicitante UNSAAC', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = InMemoryAuthRepository(latency: Duration.zero);
      final ticketRepo = InMemoryTicketRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());
      final router = createAppRouter(
        authBloc: authBloc,
        initialLocation: AppRoutes.register,
      );

      await tester.pumpWidget(
        RcuMovilApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          authRepository: authRepo,
          ticketRepository: ticketRepo,
          authBloc: authBloc,
          router: router,
        ),
      );
      await tester.pumpAndSettle();

      // Enviar vacío -> dispara validadores
      await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
      await tester.pumpAndSettle();
      expect(find.textContaining('correo institucional'), findsOneWidget);

      // Llenar formulario válido
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'María Quispe Condori');
      await tester.enterText(fields.at(1), 'Pabellón Ciencias - Lab 102');
      await tester.enterText(fields.at(2), 'maria.quispe@unsaac.edu.pe');
      await tester.enterText(fields.at(3), 'unsaac2026');
      await tester.enterText(fields.at(4), 'unsaac2026');

      await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
      await tester.pumpAndSettle();

      // Redirige a Mis Reportes con rol solicitante
      expect(find.byType(MyReportsPage), findsOneWidget);
    });

    testWidgets('PhotoPickerCard sube foto desde galería (respaldo local) y permite quitarla', (
      tester,
    ) async {
      // PNG mínimo válido de 1x1 píxel
      final png1x1 = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
        0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
        0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
      ]);

      String? uploadedUrl;
      final cubit = PhotoUploadCubit(
        repository: const LocalFallbackImageUploadRepository(),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<PhotoUploadCubit>.value(
              value: cubit,
              child: PhotoPickerCard(
                pickerService: _FakePickerService(
                  PickedPhotoData(bytes: png1x1, fileName: 'evidencia.png'),
                ),
                onImageUploaded: (u) => uploadedUrl = u,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();

      expect(uploadedUrl, isNotNull);
      expect(uploadedUrl, startsWith('data:image/png;base64,'));
      expect(find.textContaining('modo local'), findsOneWidget);

      await tester.tap(find.text('Quitar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('modo local'), findsNothing);
    });
  });
}
