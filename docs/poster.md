# Póster Académico — RCU Móvil UNSAAC

## Encabezado Institucional
- **Universidad Nacional de San Antonio Abad del Cusco (UNSAAC)**
- **Facultad de Ingeniería Eléctrica, Electrónica, Informática y Mecánica (FIEEIM)**
- **Escuela Profesional de Ingeniería Informática y de Sistemas (EPIIS)**
- **Asignatura:** Desarrollo de Software II (`IF616BIN`) — Semestre 2026-II
- **Docente:** Mtro. Ing. Yover Collantes Valer
- **Autores (Grupo 03):** Jairo Jaser Rodriguez Ccoyto (`221451`) · Joan Gonzalo Quispe Checya (`220552`)

---

## Título del Proyecto
### **RCU Móvil UNSAAC: Gestión Visual y Trazable de Incidencias TIC en Campus Universitario**

---

## 1. Problema e Impacto ODS 9
- En la UNSAAC, los reportes de fallas de Internet, switches, cableado, licencias Office y mantenimiento de equipos hacia la **Oficina de Red de Comunicaciones (RCU)** dependen de solicitudes físicas o presenciales, generando demoras, pérdida de trazabilidad y cero analítica consolidada.
- **Alineamiento ODS 9 (Metas 9.1 y 9.c) y ODS 4 (Meta 4.a):** infraestructura TIC resiliente, continuidad de laboratorios y transparencia operativa mediante tecnología móvil gratuita y multilingüe.

## 2. Solución y Arquitectura
- **Clean Architecture** en Flutter 3 / Dart 3 (`domain`, `data`, `presentation`) + `flutter_bloc` + `GoRouter` con guardián **RBAC de 3 roles** (`Solicitante`, `Técnico RCU`, `Administrador RCU`).
- **Tablero visual estilo Marketplace** con evidencia fotográfica (Cámara/Galería + API REST **Cloudinary** con reintento inteligente y respaldo local).
- **Código QR único por ticket** (`qr_flutter` + `mobile_scanner`) para atención inmediata en campo.
- **Reglas RCU estrictas:** estados terminales inmutables (`closed`/`cancelled`), solución obligatoria al cerrar, prioridad bloqueada tras primera asignación y bitácora inmutable de auditoría (`events`).
- **Inclusión cultural:** soporte en vivo en **Español, Quechua cusqueño e Inglés** + accesibilidad Material 3 (`Semantics`, botones ≥ 48 dp, modo oscuro).

## 3. Analítica y Resultados Verificados
- **Panel Analítico `fl_chart`** (`PieChart`, `BarChart`, `LineChart`) con `RepaintBoundary`, cálculo O(n) y exportación **CSV sin PII**.
- **Calidad comprobada:** `0` advertencias en `flutter analyze`, **49 pruebas automatizadas** (unitarias, BLoC, HTTP `MockClient`, widgets, E2E y benchmarks de 1 000 / 10 000 tickets), **CI en GitHub Actions** y **APK Release firmado y ofuscado**.
