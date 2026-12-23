# Informe de Rendimiento y Optimización — RCU Móvil UNSAAC

## 1. Motor Analítico O(n) (`MetricsCalculator`)

El cálculo de KPIs, distribución por área (`PieChart`), comparativo mensual (`BarChart`) y tendencia acumulada (`LineChart`) se realiza en una **sola pasada lineal O(n)** sin dependencias de UI ni consultas múltiples a red.

| Escenario de Benchmark | Presupuesto Máximo | Resultado Automatizado (`test/metrics_calculator_and_csv_test.dart`) | Estado |
|---|---:|---|---|
| **1 000 tickets sintéticos** | `< 50 ms` | Aprobado consistentemente (< 15 ms en VM Dart) | ✅ Cumple |
| **10 000 tickets sintéticos** | `< 250 ms` | Aprobado consistentemente (< 60 ms en VM Dart) | ✅ Cumple |

---

## 2. Optimización de Renderizado de UI (60 FPS)

- **Aislamiento de gráficas vectoriales:** `AreaPieChartCard`, `MonthlyBarChartCard` y `CumulativeLineChartCard` envuelven sus respectivos lienzos `fl_chart` en `RepaintBoundary`, evitando repintar los 3 gráficos durante el desplazamiento vertical del `ListView`.
- **Listas virtuales perezosas:** tanto `TicketsBoardPage` (`ListView.separated` / `GridView.builder`) como `MyReportsPage` renderizan tarjetas bajo demanda (*lazy builders*).
- **Evidencias fotográficas ligeras:** `DeviceImagePickerService` redimensiona las capturas a un máximo de `1600×1600 px` con compresión JPEG `80 %`, y `CloudinaryImageUploadRepository` valida un tope estricto de `5 MB` antes de abrir conexión HTTP.
- **Sin parpadeo de estado (`isSaving`):** durante mutaciones (`TicketCreated`, `TicketSelfAssigned`, `TicketStatusUpdated`), `TicketsBloc` emite `LinearProgressIndicator` conservando la lista visible sin volver a un spinner de pantalla completa.

---

## 3. Optimización del Binario Release Android (`prod`)

Compilado con:
```powershell
flutter build apk --release --flavor prod --obfuscate --split-debug-info=build/symbols
```

| Métrica de Empaquetado | Resultado Medido |
|---|---|
| **Reducción de fuente `MaterialIcons-Regular.otf`** (*tree-shaking*) | `1 645 184 B` → `15 888 B` (**99.0 % de reducción**) |
| **Reducción de fuente `CupertinoIcons.ttf`** (*tree-shaking*) | `257 628 B` → `848 B` (**99.7 % de reducción**) |
| **Minificación R8 + Shrink Resources** | Habilitado (`isMinifyEnabled = true`, `isShrinkResources = true`) |
| **Ofuscación Dart + Símbolos separados** | Habilitado (`build/symbols/`, fuera de Git) |
| **Tamaño final APK universal (`prod-release`)** | **68.14 MB** (incluye Firebase Core/Auth/Firestore, ML Kit QR, `fl_chart` y ABIs `armeabi-v7a`, `arm64-v8a`, `x86_64`) |
| **Firma criptográfica verificada (`apksigner`)** | `RSA-2048 / SHA-256` — `070216c93ddaba8287f3b6658798a231d6d0c29dce1460f9ca1acbf05bc6b902` |
