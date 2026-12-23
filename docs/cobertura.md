# Informe de Pruebas y Cobertura de Código — RCU Móvil UNSAAC

## 1. Resumen Ejecutivo de Calidad
- **Análisis estático (`flutter analyze`):** `0` errores, `0` advertencias, `0` sugerencias.
- **Suite automatizada (`flutter test --coverage`):** **49 / 49 pruebas aprobadas (100 %)** en ~20 s.
- **Cobertura global medida (`coverage/lcov.info`):** **`78.82 %`** (`2 773` líneas ejecutadas de `3 518` líneas instrumentadas).
- **Cobertura sobre código desacoplado de SDK Firebase nativo:** **`83.88 %`** (`2 773 / 3 306` líneas, excluyendo únicamente los dos adaptadores de infraestructura `firebase_auth_repository.dart` y `firestore_ticket_repository.dart` que invocan instancias nativas de Firebase).

---

## 2. Cobertura por Módulo Funcional

| Módulo | Líneas cubiertas (`LH`) | Líneas totales (`LF`) | Cobertura |
|---|---:|---:|---:|
| `lib/core/` (tema Material 3, l10n ES/QU/EN, `GoRouter`, config) | 368 | 392 | **93.88 %** |
| `lib/features/dashboard/` (`MetricsCalculator`, CSV sin PII, `fl_chart`) | 393 | 430 | **91.40 %** |
| `lib/features/qr/` (`TicketQrCodec`, `TicketQrCard`, `QrScannerPage`) | 73 | 88 | **82.95 %** |
| `lib/features/media/` (Cloudinary REST, respaldo local, `PhotoPickerCard`) | 140 | 179 | **78.21 %** |
| `lib/features/tickets/` (entidades, `TicketRules`, `TicketsBloc`, UI Marketplace) | 1 230 | 1 644 | **74.82 %** |
| `lib/features/auth/` (3 roles, `AuthBloc`, validadores, Login/Registro/Perfil) | 494 | 693 | **71.28 %** |
| **Total global del proyecto** | **2 773** | **3 518** | **78.82 %** |

---

## 3. Desglose de Suites Automatizadas (10 archivos de prueba)

| Archivo de Prueba | Tipo | Casos | Alcance Validado |
|---|---|---:|---|
| `test/theme_and_l10n_test.dart` | Unit | 4 | Tema claro/oscuro/semillas y diccionario trilingüe ES/QU/EN |
| `test/auth_bloc_test.dart` | Unit / BLoC (`mocktail`) | 7 | Roles, validadores, mapeador de errores Firebase y `AuthBloc` |
| `test/navigation_rbac_test.dart` | Widget / Router | 5 | Guardián RBAC en `GoRouter`, 2 vs. 4 pestañas, cambio ES→QU→EN en vivo y ruta 404 |
| `test/ticket_rules_and_mapper_test.dart` | Unit | 6 | Reglas RCU (autoasignación, bloqueo de prioridad, cierre obligatorio, terminales) y `TicketFirestoreMapper` |
| `test/tickets_bloc_test.dart` | BLoC (`bloc_test`) | 4 | `emit.forEach`, búsqueda/filtros, `isSaving` y preservación de `lastReadyState` |
| `test/cloudinary_upload_test.dart` | HTTP (`MockClient`) / Cubit | 7 | HTTP 200, reintento único en 500, NO reintento en 401, timeout, límite 5 MB y respaldo Base64 |
| `test/qr_codec_and_widget_test.dart` | Unit / Widget | 3 | Codificación/decodificación `rcu://ticket/:id`, `TicketQrCard` y validación manual |
| `test/tickets_ui_widget_test.dart` | Widget | 4 | Bandeja Marketplace, creación validada, detalle con QR y cierre obligatorio |
| `test/metrics_calculator_and_csv_test.dart` | Unit / Benchmark | 5 | KPIs, filtros, privacidad CSV sin PII y benchmarks de 1 000 y 10 000 tickets |
| `test/dashboard_page_test.dart` | Widget | 1 | `DashboardPage` con `PieChart`, `BarChart`, `LineChart`, filtros y modal CSV |
| `test/register_and_media_ui_test.dart` | Widget | 3 | `SplashPage`, `RegisterPage` y `PhotoPickerCard` (subida local y retiro) |
| `test/e2e_full_flow_test.dart` + `integration_test/app_test.dart` | E2E | 1 | Flujo integral Solicitante → Nuevo reporte → Logout → Admin → Atención → Cierre → Dashboard |
