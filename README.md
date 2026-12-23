# RCU Móvil UNSAAC — Proyecto Integrador (Grupo 03)

Aplicación móvil en **Flutter** para la gestión visual y trazable de incidencias técnicas de la **Oficina de Red de Comunicaciones de la UNSAAC (RCU)**, alineada al **ODS 9 (Infraestructura TIC Resiliente — Metas 9.1 y 9.c)** y complementariamente al **ODS 4 (Meta 4.a)**.

- **Integrantes (Grupo 03):**
  - Jairo Jaser Rodriguez Ccoyto (`221451`)
  - Joan Gonzalo Quispe Checya (`220552`)
- **Asignatura:** Desarrollo de Software II (`IF616BIN`) — UNSAAC 2026-II
- **Docente:** Mtro. Ing. Yover Collantes Valer

> **Nota sobre el alcance del proyecto:** Conforme a la retroalimentación recibida del docente tras la Unidad I, el Grupo 03 replanteó el proyecto desde una arquitectura limpia en Flutter orientada a la problemática real de la Oficina de Red de Comunicaciones de la UNSAAC (**RCU Móvil UNSAAC**), aplicando de manera progresiva todos los patrones y buenas prácticas de las Guías 01 a 10.

---

## Estado Actual del Proyecto (Bloques 1 a 6 Completados)

| Bloque | Alcance | Estado |
|---|---|---|
| **Bloque 1** | Arquitectura Clean, Material 3 (Claro/Oscuro/Sistema + semillas UNSAAC), **3 idiomas en vivo (Español, Quechua cusqueño e Inglés)** y configuración externa (`--dart-define` para Cloudinary). | ✅ Completado |
| **Bloque 2** | Autenticación con **3 roles** (`requester`, `technician`, `admin`), `AuthBloc`, recuperación de contraseña, capa `FirebaseAuthRepository` + `InMemoryAuthRepository` y navegación protegida **RBAC con `GoRouter`**. | ✅ Completado |
| **Bloque 3** | Dominio de Tickets RCU (`Ticket`, `TicketEvent`), máquina de estados inmutable (`TicketRules`), `FirestoreTicketRepository` (batch atómico + offline), `InMemoryTicketRepository`, `TicketsBloc`, `firestore.rules` e índices. | ✅ Completado |
| **Bloque 4** | Cámara/Galería (`image_picker`), API REST **Cloudinary** (`http`, timeout 15 s, 1 reintento solo transitorio, límite 5 MB, respaldo local) + **Código QR** por ticket (`qr_flutter` + `mobile_scanner` + ingreso manual). | ✅ Completado |
| **Bloque 5** | Bandeja visual estilo Marketplace con fotos (`TicketsBoardPage`), `MyReportsPage`, formulario `CreateTicketPage`, y `TicketDetailPage` con zoom, QR, auditoría en vivo, `Semantics` y acciones RBAC. | ✅ Completado |
| **Bloque 6** | Panel Analítico (`DashboardPage`) con motor puro O(n) `MetricsCalculator`, 3 gráficas `fl_chart` aisladas con `RepaintBoundary` (`PieChart`, `BarChart`, `LineChart`), filtros por periodo/área, benchmark 1k/10k y exportación **CSV sin PII**. | ✅ Completado |
| **Bloque 7** | Integración E2E, cobertura, CI GitHub Actions, APK firmado e Informe ICACIT. | ⏳ Pendiente |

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
