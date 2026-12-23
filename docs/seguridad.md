# Informe de Seguridad y Privacidad — RCU Móvil UNSAAC

## 1. Control de Acceso Basado en Roles (RBAC en 3 Capas)

La seguridad no depende únicamente de ocultar botones en la interfaz; se aplica **defensa en profundidad**:

1. **Capa de Navegación (`GoRouter.redirect`):**
   - Usuarios sin sesión son redirigidos obligatoriamente a `/login`.
   - El rol `requester` es redirigido a `/my-tickets` si intenta navegar directamente a `/tickets` o `/dashboard` (incluso por deep link).
2. **Capa de Dominio (`TicketRules`):**
   - Verifica permisos del actor antes de cada mutación: autoasignación solo por personal técnico/admin y respetando su área asignada; asignación/reasignación y cambio de prioridad solo por `admin`; bloqueo definitivo de prioridad tras la primera asignación; inmutabilidad total en estados terminales (`closed`, `cancelled`); solución obligatoria (≥ 5 caracteres) al cerrar.
3. **Capa de Servidor (`firestore.rules`):**
   - Aislamiento de lectura: `requester` solo lee documentos donde `resource.data.requesterId == request.auth.uid`; `technician` y `admin` leen la bandeja RCU.
   - Escrituras validadas en servidor: `create` exige `status == 'pending'` y `priority == 'normal'`; `update` bloquea modificaciones sobre estados terminales, impide modificar `priority` cuando `hasBeenAssigned == true` y exige `solution.size() >= 5` al cerrar.
   - Bitácora inmutable: la subcolección `tickets/{ticketId}/events/{eventId}` permite `read` y `create`, pero **prohíbe explícitamente `update` y `delete`** (`allow update, delete: if false;`).

---

## 2. Gestión de Secretos y Credenciales

- **Cero secretos hardcodeados** en Dart ni en Gradle.
- Cloudinary se inyecta únicamente en tiempo de compilación vía `--dart-define=CLOUDINARY_CLOUD_NAME=...` y `--dart-define=CLOUDINARY_UPLOAD_PRESET=...` (preset *unsigned* con cuota/tamaño limitado).
- Archivos sensibles protegidos en `.gitignore` y verificados automáticamente en CI (`.github/workflows/ci.yml`):
  - `android/app/google-services.json`
  - `ios/Runner/GoogleService-Info.plist`
  - `android/key.properties`
  - `*.jks`, `*.keystore`, `.env`, `/build/symbols/`

---

## 3. Privacidad en Analítica y Exportación CSV (Sin PII)

El exportador `MetricsCsvExporter.exportWithoutPii` genera únicamente columnas operativas anonimizadas:
`code,area,status,priority,location,created_at,attention_hours`

Se excluyen explícitamente `requesterId`, `requesterName`, correos electrónicos y nombres de técnicos. Esta garantía está verificada mediante prueba automatizada en `test/metrics_calculator_and_csv_test.dart`.

---

## 4. Endurecimiento del Binario Release (Android)

- **Ofuscación Dart** (`--obfuscate --split-debug-info=build/symbols`) para ocultar símbolos de clases y métodos en el binario final.
- **Minificación R8 y reducción de recursos** (`isMinifyEnabled = true`, `isShrinkResources = true`) con reglas específicas en `android/app/proguard-rules.pro`.
- **Firma criptográfica RSA-2048 (SHA-256)** verificada con `apksigner verify` (esquemas v2 y v3).
