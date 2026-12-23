# Manual de Usuario — RCU Móvil UNSAAC (v1.0.0)

**Sistema móvil de gestión de incidencias técnicas de la Oficina de Red de Comunicaciones UNSAAC (RCU)**  
**Autores (Grupo 03):** Jairo Jaser Rodriguez Ccoyto (`221451`) · Joan Gonzalo Quispe Checya (`220552`)  
**Alineamiento:** ODS 9 (Infraestructura TIC Resiliente) y ODS 4 (Educación de Calidad)

---

## 1. Requisitos e Instalación
- Dispositivo Android 7.0 (API 24) o superior.
- Instalar el paquete firmado `RCU_Movil_UNSAAC_v1.0.0_release.apk` (sabor `prod`).
- La aplicación funciona con conexión a Firebase/Cloudinary o en **modo local de demostración** sin configuración adicional.

---

## 2. Inicio de Sesión y Roles del Sistema

Al abrir la app, puedes iniciar sesión con tu cuenta institucional (`@unsaac.edu.pe`), crear una nueva cuenta (*Crear cuenta*), recuperar tu contraseña o usar una de las **3 cuentas de demostración** (contraseña: `rcu123`):

| Rol | Correo Demo | Pantallas disponibles | Acciones principales |
|---|---|---|---|
| **Solicitante UNSAAC** (`requester`) | `solicitante@unsaac.edu.pe` | `Reportes`, `Perfil` | Reportar incidencias con foto, consultar su estado, escanear QR, cancelar sus propios tickets mientras estén *Pendientes*. |
| **Técnico RCU** (`technician`) | `tecnico@unsaac.edu.pe` | `Bandeja`, `Reportes`, `Panel`, `Perfil` | Buscar/filtrar toda la bandeja, autoasignarse tickets pendientes de su área, avanzar estados, registrar diagnóstico + foto de reparación, consultar métricas y exportar CSV anónimo. |
| **Administrador RCU** (`admin`) | `admin@unsaac.edu.pe` | `Bandeja`, `Reportes`, `Panel`, `Perfil` | Todo lo del técnico + asignar/reasignar técnicos, cambiar prioridad (antes de la primera asignación) y cerrar/cancelar cualquier ticket abierto. |

---

## 3. Cómo Reportar una Incidencia (Solicitantes y Personal)
1. Ingresa a la pestaña **Reportes** (`/my-tickets`) y presiona el botón **«Nuevo reporte»**.
2. Completa:
   - **Título breve** (mín. 4 caracteres, ej. *"Sin Internet en Aula IN-304"*).
   - **Área de servicio RCU**: *Internet y Red*, *Switch y Cableado*, *Office y Activación* o *Mantenimiento PC*.
   - **Ubicación exacta**: elige un pabellón rápido UNSAAC o escribe aula/oficina.
   - **Descripción detallada** (mín. 8 caracteres).
   - **Fotografía de evidencia (opcional)**: toma una foto con la **Cámara** o elige desde la **Galería**.
3. Pulsa **«Publicar incidencia»**. El ticket nace automáticamente con código único (`RCU-XXXX`), estado **Pendiente**, prioridad **Normal** y código **QR** de seguimiento.

---

## 4. Atención Técnica y Escáner QR en Campo
1. En **Bandeja** (`/tickets`), usa el buscador o los filtros de estado y área.
2. Para abrir un ticket físico pegado en un equipo o switch, toca el ícono **QR** en la barra superior (`/scan-qr`) y apunta la cámara (o ingresa el código `RCU-0001` manualmente).
3. Dentro del **Detalle de Incidencia** (`/ticket/:id`):
   - Toca la fotografía para ampliarla con zoom táctil.
   - Pulsa **«Tomar ticket (Autoasignarme)»** → **«Iniciar atención»** → **«Marcar como resuelto»** → **«Cerrar ticket»**.
   - **Reglas RCU importantes:**
     - Al **cerrar** un ticket es **obligatorio** registrar la solución técnica aplicada (mín. 5 caracteres) y opcionalmente una foto de reparación.
     - Una vez **Cerrado** o **Cancelado**, el ticket pasa a **estado terminal inmutable** y conserva intacta su línea de tiempo de auditoría.
     - La **prioridad** solo puede ser modificada por el Administrador **antes de la primera asignación**.

---

## 5. Panel Analítico, Idiomas (ES / QU / EN) y Tema
- **Panel (`/dashboard`):** disponible para Técnicos y Administradores. Filtra por ventana temporal (*7 días / 30 días / Todo*) y por área técnica. Permite ver 4 KPIs, barra de cumplimiento ODS 9, 3 gráficas interactivas (`PieChart`, `BarChart`, `LineChart`) y **Exportar CSV sin PII** desde el ícono de descarga.
- **Perfil y Ajustes (`/profile`):** cambia en vivo entre **Español (`ES`)**, **Quechua cusqueño (`QU`)** e **Inglés (`EN`)**, alterna entre tema **Claro / Oscuro / Sistema** y elige entre 4 colores semilla institucionales UNSAAC.
