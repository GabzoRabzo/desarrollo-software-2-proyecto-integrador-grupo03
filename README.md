# RCU Móvil UNSAAC — Proyecto Integrador (Grupo 03)

Aplicación móvil en **Flutter** para la gestión visual y trazable de incidencias técnicas de la **Oficina de Red de Comunicaciones de la UNSAAC (RCU)**, alineada al **ODS 9 (Infraestructura TIC Resiliente — Metas 9.1 y 9.c)** y complementariamente al **ODS 4 (Meta 4.a)**.

- **Integrantes (Grupo 03):**
  - Jairo Jaser Rodriguez Ccoyto (`221451`)
  - Joan Gonzalo Quispe Checya (`220552`)
- **Asignatura:** Desarrollo de Software II (`IF616BIN`) — UNSAAC 2026-II
- **Docente:** Mtro. Ing. Yover Collantes Valer

> **Nota sobre el alcance del proyecto:** Conforme a la retroalimentación recibida del docente tras la Unidad I, el Grupo 03 replanteó el proyecto desde una arquitectura limpia en Flutter orientada a la problemática real de la Oficina de Red de Comunicaciones de la UNSAAC (**RCU Móvil UNSAAC**), aplicando de manera progresiva todos los patrones y buenas prácticas de las Guías 01 a 10.

---

## Estado Actual del Proyecto (Proyecto Integrador Completo — Bloques 1 a 7)

| Bloque | Alcance | Estado |
|---|---|---|
| **Bloque 1** | Arquitectura Clean, Material 3 (identidad institucional UNSAAC heredada de la Unidad I: Claro/Oscuro/Sistema + 4 semillas), **3 idiomas en vivo (Español, Quechua cusqueño e Inglés)** y configuración externa (`--dart-define` para Cloudinary). | ✅ Completado |
| **Bloque 2** | Autenticación con **3 roles** (`requester`, `technician`, `admin`), `AuthBloc`, recuperación de contraseña, capa `FirebaseAuthRepository` + `InMemoryAuthRepository` y navegación protegida **RBAC con `GoRouter`**. | ✅ Completado |
| **Bloque 3** | Dominio de Tickets RCU (`Ticket`, `TicketEvent`), máquina de estados inmutable (`TicketRules`), `FirestoreTicketRepository` (batch atómico + offline), `InMemoryTicketRepository`, `TicketsBloc`, `firestore.rules` e índices. | ✅ Completado |
| **Bloque 4** | Cámara/Galería (`image_picker`), API REST **Cloudinary** (`http`, timeout 15 s, 1 reintento solo transitorio, límite 5 MB, respaldo local) + **Código QR** por ticket (`qr_flutter` + `mobile_scanner` + ingreso manual). | ✅ Completado |
| **Bloque 5** | Bandeja visual estilo Marketplace con fotos (`TicketsBoardPage`), `MyReportsPage`, formulario `CreateTicketPage`, y `TicketDetailPage` con zoom, QR, auditoría en vivo, `Semantics` y acciones RBAC. | ✅ Completado |
| **Bloque 6** | Panel Analítico (`DashboardPage`) con motor puro O(n) `MetricsCalculator`, 3 gráficas `fl_chart` aisladas con `RepaintBoundary` (`PieChart`, `BarChart`, `LineChart`), filtros por periodo/área, benchmark 1k/10k y exportación **CSV sin PII**. | ✅ Completado |
| **Bloque 7** | Identidad visual institucional UNSAAC (Unidad I), prueba E2E (`integration_test/app_test.dart` + `test/e2e_full_flow_test.dart`), **49/49 pruebas** con **78.82 % de cobertura real**, CI GitHub Actions (`.github/workflows/ci.yml`), sabores Android `dev`/`prod`, APK Release firmado/ofuscado (`v1.0.0`), documentación de cierre (`docs/`) e **Informe Final ICACIT en Typst + PDF**. | ✅ Completado |

---

## Documentación de Cierre (`docs/`)
- [Informe Final ICACIT (PDF)](docs/informe_proyecto_integrador_rcu_movil.pdf) · [Fuente Typst](docs/informe_proyecto_integrador_rcu_movil.typ)
- [Manual de Usuario](docs/manual_usuario.md) · [Manual Técnico](docs/manual_tecnico.md)
- [Informe de Seguridad y Privacidad](docs/seguridad.md) · [Cobertura (78.82 %)](docs/cobertura.md) · [Rendimiento](docs/rendimiento.md)
- [Guion de Video (5 min)](docs/guion_video.md) · [Póster Académico](docs/poster.md)

---

## Cuentas de Demostración (Modo Local sin Firebase)

Mientras se vincula el proyecto real de Firebase (`google-services.json`), la app arranca automáticamente en modo local con 3 cuentas sintéticas (contraseña: `rcu123`):

| Rol | Correo | Pantalla inicial | Pestañas visibles |
|---|---|---|---|
| **Solicitante UNSAAC** | `solicitante@unsaac.edu.pe` | `/my-tickets` | `Reportes`, `Perfil` |
| **Técnico RCU** | `tecnico@unsaac.edu.pe` | `/tickets` | `Bandeja`, `Reportes`, `Panel`, `Perfil` |
| **Administrador RCU** | `admin@unsaac.edu.pe` | `/tickets` | `Bandeja`, `Reportes`, `Panel`, `Perfil` |

---

## Verificación Local

```powershell
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```
