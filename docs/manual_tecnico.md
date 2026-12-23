# Manual Técnico — RCU Móvil UNSAAC (v1.0.0)

## 1. Arquitectura General (Clean Architecture por Features)

El proyecto sigue **Clean Architecture** organizada por dominio funcional (`features/`) con separación estricta entre `domain/`, `data/` y `presentation/`:

```text
lib/
├── core/
│   ├── config/          # ApiConfig (--dart-define Cloudinary) y FirebaseStatus
│   ├── l10n/            # AppLanguage, LocaleCubit, AppStrings (ES / QU / EN)
│   ├── navigation/      # AppRoutes, GoRouter con RBAC redirect, ShellScaffold
│   ├── theme/           # AppTheme Material 3 (identidad UNSAAC Unidad I) y ThemeCubit
│   └── widgets/         # OdsInstitutionalBanner
├── features/
│   ├── splash/          # Pantalla de arranque institucional
│   ├── auth/            # 3 roles, AuthBloc, FirebaseAuthRepository + InMemoryAuthRepository
│   ├── tickets/         # Ticket, TicketEvent, TicketRules, FirestoreTicketRepository, TicketsBloc, UI Marketplace
│   ├── media/           # CloudinaryImageUploadRepository REST, respaldo local Base64, PhotoUploadCubit, PhotoPickerCard
│   ├── qr/              # TicketQrCodec, TicketQrCard (qr_flutter), QrScannerPage (mobile_scanner)
│   └── dashboard/       # MetricsCalculator O(n), MetricsCsvExporter sin PII, fl_chart RepaintBoundary, DashboardPage
├── app.dart             # Inyección de dependencias (MultiRepositoryProvider + MultiBlocProvider)
└── main.dart            # Arranque seguro con detección opcional de Firebase
```

---

## 2. Patrones de Ingeniería Aplicados (Guías 01–10)
- **Gestión de estado reactiva (Guías 02 y 06):** `flutter_bloc` con eventos y estados sellados (`sealed class`), `Equatable`, y `emit.forEach` sobre streams en tiempo real (`TicketsBloc`), preservando `lastReadyState` en `TicketsFailure`.
- **Navegación declarativa con RBAC (Guía 04):** `GoRouter` con `StatefulShellRoute.indexedStack` de 4 ramas y `redirect` reactivo mediante `GoRouterRefreshStream(authBloc.stream)` que bloquea `/tickets` y `/dashboard` para el rol `requester`.
- **Persistencia en la nube y offline (Guías 03, 05 y 06):** `FirebaseAuth` + `Cloud Firestore` con escrituras atómicas `WriteBatch` (ticket + subcolección inmutable `events`) y caché local persistente. Respaldo automático en memoria si no existe `google-services.json`.
- **Cliente REST externo (Guía 07):** `CloudinaryImageUploadRepository` usando `http.MultipartRequest` con `http.Client` inyectable, timeout de 15 s, límite previo de 5 MB y **reintento único únicamente para fallos transitorios** (5xx / red / timeout; 401/403/413 nunca se reintentan).
- **Analítica de alto rendimiento (Guía 08):** `MetricsCalculator` lineal O(n), 3 gráficas `fl_chart` aisladas en `RepaintBoundary` y exportación CSV sin PII.
- **Calidad y distribución (Guías 09 y 10):** pruebas unitarias, BLoC (`bloc_test` + `mocktail`), HTTP (`MockClient`), widgets, benchmark 1k/10k, E2E (`integration_test`), CI GitHub Actions, sabores Android `dev`/`prod`, firma condicional y ofuscación R8.

---

## 3. Compilación y Ejecución Local

### Desarrollo (modo local sin Firebase/Cloudinary)
```powershell
flutter pub get
flutter run --flavor dev
```

### Con Cloudinary real (sin exponer secretos en código)
```powershell
flutter run --flavor dev `
  --dart-define=CLOUDINARY_CLOUD_NAME=tu_cloud `
  --dart-define=CLOUDINARY_UPLOAD_PRESET=tu_preset_unsigned
```

### Release producción firmado y ofuscado
```powershell
flutter build apk --release --flavor prod `
  --obfuscate --split-debug-info=build/symbols
```

### Pruebas y calidad
```powershell
flutter analyze
flutter test --coverage
```
