#set document(
  title: [Informe Final del Proyecto Integrador — RCU Móvil UNSAAC (ODS 9)],
  author: ("Jairo Jaser Rodriguez Ccoyto", "Joan Gonzalo Quispe Checya"),
  date: auto,
)

#set text(
  font: "Segoe UI",
  size: 10.5pt,
  lang: "es",
  spacing: 112%,
)

#set page(
  paper: "a4",
  margin: (top: 2.1cm, bottom: 2.1cm, left: 2.2cm, right: 2.2cm),
  header: context {
    if counter(page).get().first() > 1 [
      #grid(
        columns: (1fr, auto),
        align: (left, right),
        text(size: 8.5pt, fill: rgb("#4a5568"))[UNSAAC · FIEEIM · EPIIS — Desarrollo de Software II (IF616BIN)],
        text(size: 8.5pt, fill: rgb("#7a1b28"), weight: "bold")[Grupo 03 · RCU Móvil UNSAAC (ODS 9)]
      )
      #line(length: 100%, stroke: 0.5pt + rgb("#cbd5e0"))
    ]
  },
  footer: context {
    if counter(page).get().first() > 1 [
      #line(length: 100%, stroke: 0.5pt + rgb("#cbd5e0"))
      #v(2pt)
      #grid(
        columns: (1fr, auto),
        align: (left, right),
        text(size: 8pt, fill: rgb("#718096"))[Informe Técnico Final ICACIT — Anexo 01 · Semestre 2026-II],
        text(size: 8.5pt, weight: "bold", fill: rgb("#1a365d"))[Página #counter(page).display("1")]
      )
    ]
  }
)

#set par(
  justify: true,
  leading: 0.72em,
  first-line-indent: 0pt,
)

#show heading.where(level: 1): it => block(
  above: 16pt, below: 8pt,
  text(weight: "bold", size: 14pt, fill: rgb("#1a365d"))[#it.body]
)

#show heading.where(level: 2): it => block(
  above: 12pt, below: 6pt,
  text(weight: "bold", size: 11.5pt, fill: rgb("#7a1b28"))[#it.body]
)

#show heading.where(level: 3): it => block(
  above: 9pt, below: 4pt,
  text(weight: "bold", size: 10.5pt, fill: rgb("#2d3748"))[#it.body]
)

#show raw.where(block: true): it => block(
  fill: rgb("#f8fafc"),
  stroke: 0.5pt + rgb("#e2e8f0"),
  inset: 9pt,
  radius: 6pt,
  width: 100%,
  text(size: 8.5pt, font: "Consolas")[#it]
)

#set table(
  stroke: 0.5pt + rgb("#cbd5e0"),
  inset: 6pt,
)

// =============================================================================
// PORTADA INSTITUCIONAL (ESTILO UNIDAD I — ANEXO 01 ICACIT)
// =============================================================================
#align(center)[
  #v(0.3cm)
  #grid(
    columns: (68pt, 1fr, 68pt),
    align: (left + horizon, center + horizon, right + horizon),
    image("assets/logo-unsaac.png", width: 64pt),
    [
      #set text(hyphenate: false)
      #text(weight: "bold", size: 11pt, fill: rgb("#1a365d"))[UNIVERSIDAD NACIONAL DE SAN ANTONIO ABAD DEL CUSCO]\
      #v(2pt)
      #text(weight: "bold", size: 8.8pt, fill: rgb("#4a5568"))[FACULTAD DE INGENIERÍA ELÉCTRICA, ELECTRÓNICA, INFORMÁTICA Y MECÁNICA]\
      #v(1pt)
      #text(weight: "bold", size: 8.8pt, fill: rgb("#7a1b28"))[ESCUELA PROFESIONAL DE INGENIERÍA INFORMÁTICA Y DE SISTEMAS]
    ],
    image("assets/logo-info.jpg", width: 64pt)
  )

  #v(0.7cm)
  #line(length: 100%, stroke: 1.5pt + rgb("#1a365d"))
  #v(0.5cm)

  #text(weight: "bold", size: 16pt, fill: rgb("#1a365d"))[
    INFORME FINAL DEL PROYECTO INTEGRADOR
  ]\
  #v(6pt)
  #text(weight: "bold", size: 13pt, fill: rgb("#7a1b28"))[
    RCU MÓVIL UNSAAC: APLICATIVO MÓVIL VISUAL Y TRAZABLE PARA LA GESTIÓN DE INCIDENCIAS TIC EN LA RED DE COMUNICACIONES UNSAAC
  ]\
  #v(6pt)
  #text(weight: "medium", size: 10.5pt, fill: rgb("#2d3748"))[
    *Alineamiento ODS:* ODS 9 (Industria, Innovación e Infraestructura — Metas 9.1 y 9.c)\
    y complementariamente ODS 4 (Educación de Calidad — Meta 4.a)
  ]

  #v(0.5cm)
  #line(length: 100%, stroke: 1.5pt + rgb("#1a365d"))
  #v(0.6cm)

  #block(
    width: 94%,
    stroke: 0.6pt + rgb("#cbd5e0"),
    inset: 13pt,
    radius: 8pt,
    fill: rgb("#f8fafc")
  )[
    #grid(
      columns: (auto, 1fr),
      row-gutter: 8pt,
      column-gutter: 12pt,
      align: (left + top, left + top),
      text(weight: "bold", fill: rgb("#1a365d"))[Asignatura:], [Desarrollo de Software II (`IF616BIN`) — Semestre Académico 2026-II],
      text(weight: "bold", fill: rgb("#1a365d"))[Docente Titular:], [Mtro. Ing. Yover Collantes Valer],
      text(weight: "bold", fill: rgb("#1a365d"))[Equipo de Trabajo:], [Grupo 03],
      text(weight: "bold", fill: rgb("#1a365d"))[Integrantes:], [
        • *Jairo Jaser Rodriguez Ccoyto* (Código: `221451`)\
        • *Joan Gonzalo Quispe Checya* (Código: `220552`)
      ],
      text(weight: "bold", fill: rgb("#1a365d"))[Criterios ICACIT:], [Criterio 1, Criterio 3 (Diseño), Criterio 5 (Herramientas), Criterio 7 (Sostenibilidad)],
      text(weight: "bold", fill: rgb("#1a365d"))[Repositorio GitHub:], [https://github.com/GabzoRabzo/desarrollo-software-2-proyecto-integrador-grupo03],
      text(weight: "bold", fill: rgb("#1a365d"))[Versión y Artefacto:], [Flutter 3 / Dart 3 · Release `v1.0.0` (`RCU_Movil_UNSAAC_v1.0.0_release.apk` firmado)]
    )
  ]

  #v(1.0cm)
  #text(size: 10pt, fill: rgb("#718096"))[
    *Cusco – Perú*\
    *Diciembre de 2026*
  ]
]

#pagebreak()

// =============================================================================
// RESUMEN EJECUTIVO E ÍNDICE
// =============================================================================
= 1. Resumen Ejecutivo

El presente informe técnico documenta el diseño, implementación, aseguramiento de la calidad y empaquetado de producción de *RCU Móvil UNSAAC*, una aplicación móvil desarrollada en *Flutter 3* y *Dart 3* para la *Oficina de Red de Comunicaciones de la Universidad Nacional de San Antonio Abad del Cusco (RCU)*. El proyecto replantea y consolida la propuesta inicial de la Unidad I —preservando su identidad visual institucional UNSAAC (Granate `#7A1B28`, Azul Marino `#1A365D`, Dorado Heráldico `#C9A227` y banners ODS)— para resolver una necesidad operativa real del campus universitario: la atención descentralizada, visual y trazable de incidencias de conectividad, switches, cableado estructurado, licenciamiento Office y mantenimiento de equipos.

La solución se construyó en siete bloques incrementales siguiendo *Clean Architecture* por funcionalidades (`domain`, `data`, `presentation`), gestión reactiva con `flutter_bloc`, navegación declarativa protegida con *RBAC de 3 roles* (`Solicitante UNSAAC`, `Técnico RCU` y `Administrador RCU`) en `GoRouter`, persistencia reactiva en *Cloud Firestore* con escrituras atómicas (`WriteBatch`), reglas de servidor (`firestore.rules`) y modo offline/demo automático, subida fotográfica contra la API REST de *Cloudinary* con reintento inteligente únicamente en errores transitorios, generación y escaneo de *códigos QR* en campo, soporte en vivo en *tres idiomas* (*Español*, *Quechua cusqueño* e *Inglés*) y un *Panel Analítico* con `fl_chart` y exportación *CSV sin PII*.

Las verificaciones automatizadas confirman *0 errores* en `flutter analyze`, *49 de 49 pruebas aprobadas* (incluyendo pruebas unitarias, BLoC, HTTP con `MockClient`, widgets, flujo *End-to-End* y benchmarks O(n) de 1 000 y 10 000 tickets), una *cobertura global medida de 78.82 %* (`2 773 / 3 518` líneas en `coverage/lcov.info`), pipeline CI en GitHub Actions y un paquete Android Release *ofuscado y firmado criptográficamente* (`RCU_Movil_UNSAAC_v1.0.0_release.apk`, 68.14 MB).

#v(6pt)
*Palabras Clave:* Flutter, Clean Architecture, BLoC, RBAC, Cloud Firestore, Cloudinary REST, Código QR, ODS 9, Quechua cusqueño, fl_chart, ICACIT.

#v(10pt)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e0"))
#outline(title: [Índice de Contenidos], indent: 1.4em, depth: 2)

#pagebreak()

// =============================================================================
// 2. PROBLEMÁTICA, ALCANCE Y ALINEAMIENTO ODS
// =============================================================================
= 2. Problemática, Alcance y Alineamiento con los ODS

== 2.1 Diagnóstico de la Problemática en la UNSAAC
En la Ciudad Universitaria de Perayoc y las distintas facultades de la UNSAAC, la *Oficina de Red de Comunicaciones (RCU)* atiende diariamente decenas de incidencias críticas: pérdida de salida a Internet en laboratorios, puertos uplink dañados en switches de piso, cables UTP rotos, activación de Microsoft Office institucional y mantenimiento preventivo/correctivo de computadoras administrativas. Actualmente, gran parte de estos requerimientos se gestionan mediante documentos físicos o visitas presenciales, lo que ocasiona:
- Demoras innecesarias en la identificación visual del fallo y su ubicación exacta.
- Ausencia de trazabilidad en tiempo real para el solicitante (docentes, estudiantes o administrativos).
- Falta de indicadores consolidados de volumen por área y tiempo promedio de atención.

== 2.2 Alineamiento con los Objetivos de Desarrollo Sostenible (ODS)
- *ODS 9 — Industria, Innovación e Infraestructura (Metas 9.1 y 9.c):* Fortalece la resiliencia y continuidad operativa de la infraestructura TIC universitaria mediante respuesta rápida en campo (fotografía + QR) y analítica basada en evidencia.
- *ODS 4 — Educación de Calidad (Meta 4.a):* Asegura que los laboratorios de cómputo y aulas tecnológicas permanezcan operativos para el aprendizaje, reduciendo interrupciones académicas y promoviendo inclusión lingüística con interfaz en *Quechua cusqueño (`QU`)*.

== 2.3 Evolución desde la Unidad I
Atendiendo la retroalimentación del docente tras la Unidad I, el Grupo 03 reenfocó el dominio hacia el sistema real de la RCU buscando un punto medio sólido y defendible: un tablero visual intuitivo estilo *Marketplace* con fotografías de evidencia, combinado con reglas de negocio reales de la ticketera RCU y la identidad estética institucional UNSAAC de la Unidad I.

// =============================================================================
// 3. ARQUITECTURA DE SOFTWARE Y REGLAS DE NEGOCIO
// =============================================================================
= 3. Arquitectura de Software, Seguridad y Reglas de Negocio

== 3.1 Clean Architecture por Funcionalidades
La estructura de `lib/` desacopla completamente las reglas de dominio de los detalles de UI, Firebase y HTTP:

#table(
  columns: (auto, 1fr, auto),
  fill: (x, y) => if y == 0 { rgb("#1a365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
  text(fill: white, weight: "bold")[Capa / Módulo],
  text(fill: white, weight: "bold")[Responsabilidad Principal],
  text(fill: white, weight: "bold")[Patrones / Paquetes],
  [`core/`], [Identidad visual UNSAAC Material 3 (`AppTheme`), diccionario trilingüe (`ES/QU/EN`), `GoRouter` con RBAC, `OdsInstitutionalBanner`, configuración externa `--dart-define`.], [`ThemeCubit`, `LocaleCubit`, `GoRouter`],
  [`features/auth/`], [Autenticación con 3 roles (`requester`, `technician`, `admin`), registro, recuperación de contraseña, perfil y respaldo local demo.], [`AuthBloc`, `firebase_auth`],
  [`features/tickets/`], [Entidades `Ticket` y `TicketEvent`, motor puro `TicketRules`, persistencia `FirestoreTicketRepository` (`WriteBatch` + offline), `TicketsBloc` (`emit.forEach`) y UI Marketplace.], [`cloud_firestore`, `flutter_bloc`],
  [`features/media/`], [Captura por cámara/galería, subida REST a Cloudinary (límite 5 MB, timeout 15 s, 1 reintento solo en fallos transitorios) y respaldo local Data URI.], [`image_picker`, `http`, `PhotoUploadCubit`],
  [`features/qr/`], [Codificador `rcu://ticket/<id>`, tarjeta generadora `TicketQrCard` y escáner en campo `QrScannerPage` con alternativa manual accesible.], [`qr_flutter`, `mobile_scanner`],
  [`features/dashboard/`], [Motor lineal O(n) `MetricsCalculator`, exportador `MetricsCsvExporter` sin PII y 3 gráficas vectoriales aisladas en `RepaintBoundary`.], [`fl_chart`, `RepaintBoundary`],
)

== 3.2 Reglas de Negocio RCU y Seguridad RBAC en 3 Capas
Las reglas críticas del negocio se hacen cumplir simultáneamente en `GoRouter`, en el motor puro `TicketRules` y en las reglas de servidor `firestore.rules`:
1. *Aislamiento por Rol (3 roles):* El `Solicitante` accede únicamente a `Reportes` y `Perfil` y solo lee sus propias incidencias; `Técnico` y `Administrador` acceden a las 4 pestañas (`Bandeja`, `Reportes`, `Panel`, `Perfil`).
2. *Máquina de Estados Finita:* `pending → assigned → inProgress → resolved → closed` (y cancelación controlada `cancelled`).
3. *Estados Terminales Inmutables:* Un ticket `closed` o `cancelled` no admite ninguna modificación ni reasignación.
4. *Solución Obligatoria al Cerrar:* Pasar a `closed` exige un diagnóstico técnico de al menos 5 caracteres (con foto opcional de reparación).
5. *Bloqueo de Prioridad:* Todo ticket nace con prioridad `normal`; solo el Administrador puede modificarla y únicamente *antes de la primera asignación* (`hasBeenAssigned == false`).
6. *Bitácora Inmutable de Auditoría:* Cada acción escribe atómicamente en `tickets/{id}/events/{eventId}` donde `update` y `delete` están prohibidos (`allow update, delete: if false;`).

// =============================================================================
// 4. INTERFAZ VISUAL, ACCESIBILIDAD E INTERNACIONALIZACIÓN
// =============================================================================
= 4. Diseño Visual UNSAAC, Accesibilidad e Internacionalización

- *Identidad Visual Heredada de la Unidad I:* Cabeceras sólidas en Granate UNSAAC (`#7A1B28`), fondo cálido `#F6F3EE`, tarjetas blancas con borde `#E2DCD2`, banner institucional *ODS 9* en gradiente azul marino (`#1D3547 → #1A365D`) y barra de progreso *Cumplimiento de Resolución RCU (ODS 9)*.
- *Personalización y Modo Oscuro:* Soporte completo *Claro / Oscuro / Sistema* más 4 colores semilla institucionales persistidos con `SharedPreferences`.
- *Accesibilidad Material 3:* Botones con objetivo táctil mínimo de `48 dp`, chips de estado/prioridad que combinan *ícono + texto + color* (sin depender solo del color) y anotaciones `Semantics` para lectores de pantalla.
- *Trilingüismo en Vivo:* Cambio instantáneo sin reinicio entre *Español (`ES`)*, *Quechua cusqueño (`QU`)* e *Inglés (`EN`)* en todas las pantallas.

// =============================================================================
// 5. CALIDAD, COBERTURA, RENDIMIENTO Y DISTRIBUCIÓN RELEASE
// =============================================================================
= 5. Verificación de Calidad, Rendimiento y Distribución

== 5.1 Resultados de Pruebas y Cobertura Real (`coverage/lcov.info`)
Se ejecutaron *49 pruebas automatizadas* distribuidas en 11 archivos de prueba (unitarias, BLoC con `mocktail`/`bloc_test`, HTTP con `MockClient`, widgets, privacidad CSV, benchmarks 1k/10k y flujo *End-to-End* completo):

#table(
  columns: (1fr, auto, auto, auto),
  fill: (x, y) => if y == 0 { rgb("#1a365d") } else if y == 7 { rgb("#eef2ff") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
  text(fill: white, weight: "bold")[Módulo Funcional],
  text(fill: white, weight: "bold")[Líneas Cubiertas],
  text(fill: white, weight: "bold")[Líneas Totales],
  text(fill: white, weight: "bold")[Cobertura],
  [`lib/core/` (Tema, L10n ES/QU/EN, Router RBAC, Config)], [368], [392], [*93.88 %*],
  [`lib/features/dashboard/` (KPIs, CSV sin PII, `fl_chart`)], [393], [430], [*91.40 %*],
  [`lib/features/qr/` (Codec QR, Tarjeta y Escáner)], [73], [88], [*82.95 %*],
  [`lib/features/media/` (Cloudinary REST, Respaldo, UI)], [140], [179], [*78.21 %*],
  [`lib/features/tickets/` (Reglas, BLoC, UI Marketplace)], [1 230], [1 644], [*74.82 %*],
  [`lib/features/auth/` (3 Roles, BLoC, Login/Registro/Perfil)], [494], [693], [*71.28 %*],
  [*Total Global del Proyecto (`flutter test --coverage`)*], [*2 773*], [*3 518*], [*78.82 %*],
)

*Análisis estático (`flutter analyze`):* `0` errores, `0` advertencias y `0` sugerencias.

== 5.2 Rendimiento y Privacidad en Analítica
- *Benchmarks O(n):* `MetricsCalculator.compute` procesa *1 000 tickets en < 50 ms* y *10 000 tickets en < 250 ms* en una sola pasada lineal.
- *Aislamiento visual:* Todas las gráficas (`PieChart`, `BarChart`, `LineChart`) están aisladas con `RepaintBoundary`.
- *Privacidad CSV sin PII:* `MetricsCsvExporter` exporta exclusivamente `code,area,status,priority,location,created_at,attention_hours`, omitiendo nombres, correos y UIDs (validado por prueba automatizada).

== 5.3 Empaquetado Release, Firma Criptográfica y CI/CD
- *Sabores Android:* `dev` (`pe.edu.unsaac.rcu_movil_unsaac.dev`) y `prod` (`pe.edu.unsaac.rcu_movil_unsaac`) coexistentes en un mismo dispositivo.
- *Endurecimiento:* Minificación R8, reducción de recursos, *tree-shaking* de íconos (*99.0 %* en `MaterialIcons` y *99.7 %* en `CupertinoIcons`) y ofuscación Dart (`--obfuscate --split-debug-info=build/symbols`).
- *Artefacto firmado:* `RCU_Movil_UNSAAC_v1.0.0_release.apk` (*68.14 MB*), verificado con `apksigner verify`:
  - *Certificado DN:* `CN=Grupo 03 RCU Movil UNSAAC, OU=EPIIS, O=UNSAAC, L=Cusco, ST=Cusco, C=PE`
  - *SHA-256:* `070216c93ddaba8287f3b6658798a231d6d0c29dce1460f9ca1acbf05bc6b902`
- *Integración Continua (`.github/workflows/ci.yml`):* Ejecuta automáticamente `flutter analyze`, `flutter test --coverage` y auditoría de cero secretos en Git en cada `push` y `pull_request`.

// =============================================================================
// 6. CONCLUSIONES Y RECOMENDACIONES
// =============================================================================
= 6. Conclusiones y Trabajo Futuro

1. *Cumplimiento integral:* RCU Móvil UNSAAC integra de forma coherente las competencias de las diez guías del curso (Material 3, BLoC, Firebase Auth, GoRouter RBAC, Cloud Firestore offline, API REST con reintentos, analítica `fl_chart`, testing con cobertura > 75 % y distribución release firmada).
2. *Impacto institucional (ODS 9 y ODS 4):* Digitalizar los reportes con evidencia fotográfica, códigos QR e interfaz trilingüe reduce drásticamente el tiempo de diagnóstico técnico y mejora la disponibilidad de los laboratorios de la UNSAAC.
3. *Trabajo futuro:* Incorporar notificaciones push (Firebase Cloud Messaging) para alertas de tickets críticos y sincronización bidireccional con el portal web institucional de la RCU.

#pagebreak()

// =============================================================================
// ANEXOS A, B y C
// =============================================================================
= Anexo A — Documentación Complementaria del Repositorio

Todos los documentos de cierre se encuentran versionados en la carpeta `docs/` del repositorio:
- `docs/manual_usuario.md`: Guía de instalación, roles demo, creación de incidencias, escáner QR y panel analítico.
- `docs/manual_tecnico.md`: Arquitectura Clean, patrones aplicados y comandos de compilación (`dev` / `prod`).
- `docs/seguridad.md`: Defensa en profundidad RBAC en 3 capas, gestión de secretos y endurecimiento del APK.
- `docs/cobertura.md` y `docs/rendimiento.md`: Métricas detalladas de cobertura (`78.82 %`), benchmarks y APK release.
- `docs/guion_video.md` y `docs/poster.md`: Guion de sustentación de 5 minutos y contenido del póster académico.

= Anexo B — Matriz de Verificación de Requisitos Obligatorios

#table(
  columns: (1fr, auto, 1fr),
  fill: (x, y) => if y == 0 { rgb("#1a365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
  text(fill: white, weight: "bold")[Requisito de la Consigna],
  text(fill: white, weight: "bold")[Estado],
  text(fill: white, weight: "bold")[Evidencia Verificada],
  [Mínimo 6 pantallas navegables], [✅], [9 pantallas reales (`Splash`, `Login`, `Register`, `Board`, `MyReports`, `Create`, `Detail`, `Dashboard`, `Profile` + `QrScanner`)],
  [Mínimo 2 roles con RBAC], [✅], [3 roles (`requester`, `technician`, `admin`) protegidos en Router, Dominio y `firestore.rules`],
  [Backend nube + modo offline], [✅], [Firebase Auth + Cloud Firestore (`WriteBatch` + caché) y modo local automático],
  [API REST externa con reintentos], [✅], [Cloudinary Multipart REST (`http`), timeout 15 s, 1 reintento solo en transitorios],
  [Mínimo 1 servicio de dispositivo], [✅], [2 servicios: Cámara/Galería (`image_picker`) y Generador/Escáner QR (`qr_flutter` + `mobile_scanner`)],
  [Mínimo 2 idiomas], [✅], [3 idiomas en vivo: Español (`ES`), Quechua cusqueño (`QU`) e Inglés (`EN`)],
  [Material 3, modo oscuro y accesibilidad], [✅], [Identidad UNSAAC Unidad I, Claro/Oscuro/Sistema, 4 semillas, botones ≥ 48 dp, `Semantics`],
  [≥ 10 pruebas unit/widget + 1 E2E], [✅], [49 pruebas aprobadas (11 suites + E2E + benchmarks 1k/10k), cobertura *78.82 %*],
  [APK release firmado y CI/CD], [✅], [APK `prod` firmado RSA-2048/SHA-256 + ofuscado + `.github/workflows/ci.yml`],
  [GitFlow (`main`, `develop`, `feat/*`)], [✅], [Ramas `main`, `develop` y `feat/bloque-1` a `feat/bloque-7` con commits atómicos en español],
)

#pagebreak()

= Anexo C — Declaración de Uso Responsable de Inteligencia Artificial

En cumplimiento de la política de transparencia académica de la asignatura *Desarrollo de Software II (IF616BIN)*, los integrantes del *Grupo 03* declaran haber empleado el asistente de inteligencia artificial *Claude Sonnet 5.5* como herramienta de apoyo durante el desarrollo del proyecto en las siguientes actividades:
- *Asistencia técnica utilizada:* estructuración inicial de capas Clean Architecture, revisión de reglas de seguridad `firestore.rules`, diseño de pruebas automatizadas (`bloc_test`, `MockClient`, benchmarks) y verificación de redacción técnica del informe ICACIT.
- *Validación y autoría del equipo:* todas las decisiones de dominio (adaptación de reglas reales de la Oficina RCU UNSAAC, diseño visual institucional heredado de la Unidad I, validación de la traducción al Quechua cusqueño, ejecución de pruebas, verificación de cobertura, firma del APK y sustentación técnica) fueron revisadas, probadas y aprobadas íntegramente por los autores.

#v(1.2cm)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 24pt,
  align: center,
  [
    #line(length: 85%, stroke: 0.6pt + rgb("#4a5568"))
    #v(4pt)
    *Jairo Jaser Rodriguez Ccoyto*\
    Código: `221451` — Grupo 03
  ],
  [
    #line(length: 85%, stroke: 0.6pt + rgb("#4a5568"))
    #v(4pt)
    *Joan Gonzalo Quispe Checya*\
    Código: `220552` — Grupo 03
  ]
)
