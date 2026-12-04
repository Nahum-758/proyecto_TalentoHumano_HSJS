# TalentHuman HSJS — Talento Humano del Hospital San José Satélite

App móvil (Flutter + Supabase) para que el área de Recursos Humanos del Hospital San José Satélite gestione empleados, solicitudes de vacaciones y permisos, incidencias y reportes.

**Autor:** Camarillo Solano Ángel Nahúm  
**Versión actual:** 1.1.0 (compilación 2)  
**Plataforma:** Android  
**Identificador:** `mx.utng.talentohumano.hsjs`

---

## Guía de instalación

**Requisitos:** teléfono Android (7.0 o superior recomendado), unos 150 MB libres y conexión a internet (los datos se guardan en línea).

| Canal | Enlace |
| --- | --- |
| GitHub Releases | [Última versión](../../releases/latest) — archivo `app-release.apk` |
| Uptodown | *(pega aquí el enlace de la ficha cuando la aprueben)* |

### Opción A: desde GitHub Releases

1. En el teléfono, abre el enlace **Última versión** de la tabla.
2. En la sección **Assets**, toca **app-release.apk** para descargarlo (unos 57 MB).
3. Cuando termine, toca la notificación de descarga o abre el archivo desde **Archivos → Descargas**.
4. Si Android muestra *"Por tu seguridad, el teléfono no puede instalar apps desconocidas"*, toca **Configuración** y activa **Permitir de esta fuente** solo para la app desde la que abriste el archivo (Chrome o Archivos). Regresa con la flecha atrás.
5. Toca **Instalar**. Si aparece un aviso de Google Play Protect, toca **Más detalles → Instalar de todas formas**: sale porque la app no viene de Play Store.
6. Toca **Abrir**. La app queda en el menú con el ícono de TalentHuman HSJS.

### Opción B: desde Uptodown

1. Abre el enlace de Uptodown en el teléfono y toca **Descargar**.
2. Sigue los pasos 3 a 6 de la opción A.

### Primer uso

1. Escribe el correo y la contraseña que te dio Recursos Humanos. **No hay registro público**: las cuentas las crea RH.
2. Marca **Recordarme** si no quieres escribirlos cada vez.
3. Según tu cuenta, la app abre el panel de **RH** o el de **empleado** (ver [Guía de uso](#guía-de-uso)).

### Actualizar o desinstalar

- **Actualizar:** descarga el APK nuevo e instálalo encima; tus datos se conservan porque están en línea.
- **Si la instalación falla** con *"App no instalada"*, desinstala primero la versión anterior (sobre todo si era una versión de prueba) y vuelve a instalar.
- **Desinstalar:** mantén presionado el ícono → **Desinstalar**.

## Funciones

**Administrador de Recursos Humanos**
- Alta, edición y baja de empleados: número de empleado, puesto, departamento y estado laboral.
- Autorizar o rechazar solicitudes de vacaciones y permisos, validando el saldo disponible.
- Registro de incidencias (reconocimientos y sanciones).
- Catálogos de departamentos y puestos; calendario de días festivos oficiales.
- Reportes de plantilla, bajas, solicitudes, vacaciones e incidencias, exportables a **Word, Excel y PDF**.
- Creación de cuentas de acceso para los empleados.

**Empleado**
- Consulta de antigüedad y saldos de vacaciones y permisos.
- Solicitud de vacaciones o permisos y cancelación de las pendientes.
- Avisos dentro de la app cuando RH responde.

**Limitaciones conocidas:** solo Android; los avisos aparecen dentro de la app, no como notificación del teléfono.

## Guía de uso

La app tiene dos tipos de cuenta. Al iniciar sesión, cada usuario entra directamente a su panel:

| Rol | Qué ve al entrar | Menú inferior |
| --- | --- | --- |
| Administrador de RH | Panel de Recursos Humanos | Solicitudes · Empleados · Tabla Vac. Antigüedad · Incidencias · Catálogos · Reportes |
| Empleado | Su propio panel | Inicio · Vacaciones · Solicitudes |

> **Cuentas de prueba:** por seguridad no se publican en este repositorio. Las cuentas de prueba (una de RH y una de empleado, con datos ficticios) se entregan aparte a quien evalúa la app.

<p align="center">
  <img src="docs/capturas/01_inicio_sesion.jpg" width="230" alt="Pantalla de inicio de sesión">
</p>

### Como administrador de RH

1. **Iniciar sesión** con el correo y la contraseña de RH. Marca *Recordarme* para no volver a escribirlos.
2. **Preparar catálogos** (pestaña *Catálogos*): da de alta departamentos y puestos con **Nuevo**. En *Calendario* usa **Cargar días de descanso oficiales (LFT)** para registrar los festivos del año.
3. **Dar de alta un empleado** (pestaña *Empleados* → **Nuevo empleado**): captura nombre, número de empleado, departamento, puesto, fecha de ingreso, rol, **correo de acceso** y **contraseña inicial**. Con eso se crea su cuenta para entrar a la app.
4. **Editar o dar de baja**: en la tarjeta del empleado, el menú ⋮ tiene *Editar datos y saldos*, *Dar de baja* y *Reactivar colaborador*.
5. **Atender solicitudes** (pestaña *Solicitudes*): la campana muestra cuántas hay pendientes. Filtra por estado o tipo y pulsa **Autorizar** o **Rechazar**. La app no deja autorizar más días de los que el empleado tiene disponibles.
6. **Registrar incidencias** (pestaña *Incidencias*): reconocimientos o sanciones de un colaborador.
7. **Generar reportes** (pestaña *Reportes*): elige el tipo (plantilla, bajas, solicitudes, vacaciones o incidencias), los filtros y pulsa **Generar**. Desde el menú ⋮ del reporte se exporta a **Word, Excel o PDF** y se comparte.
8. **Cerrar sesión** con el botón de la esquina superior.

<p align="center">
  <img src="docs/capturas/07_empleados.jpg" width="230" alt="Lista de empleados con el botón Nuevo empleado">
  <img src="docs/capturas/03_rh_solicitud_pendiente.png" width="230" alt="Solicitud pendiente en el panel de RH">
  <img src="docs/capturas/04_reporte_exportar.png" width="230" alt="Reporte con opciones de exportación">
  <img src="docs/capturas/05_catalogos.jpg" width="230" alt="Catálogo de departamentos">
</p>

### Como empleado

1. **Iniciar sesión** con el correo y la contraseña que le dio RH.
2. **Inicio**: ve su número de empleado, puesto, estado laboral, antigüedad y saldos de permisos. Desde aquí puede **Pedir vacaciones** o **Pedir permiso** (entrada tarde, salida antes, falta con o sin goce, día de cumpleaños, etc.).
3. **Vacaciones**: consulta los días que le corresponden por antigüedad, los usados, los restantes y la vigencia del ciclo; pulsa **Nueva solicitud de vacaciones**.
4. **Solicitudes**: revisa el estado de cada solicitud (pendiente, autorizada, rechazada o cancelada) y puede **Cancelar** las que siguen pendientes.
5. **Notificaciones**: la campana avisa cuando RH autoriza o rechaza una solicitud.

<p align="center">
  <img src="docs/capturas/02_empleado_solicitudes.png" width="230" alt="Mis solicitudes del empleado">
  <img src="docs/capturas/06_validacion_vacaciones.png" width="230" alt="Validación de antigüedad en vacaciones">
</p>

## Pruebas de funcionamiento

Pruebas manuales hechas sobre el APK publicado (versión 1.1.0) en un teléfono Android, con datos ficticios.

| # | Rol | Prueba | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| 1 | Ambos | Iniciar sesión con una contraseña incorrecta | Mensaje de error; no entra | ✅ Correcto |
| 2 | RH | Iniciar sesión con la cuenta de RH | Abre el panel de RH | ✅ Correcto |
| 3 | RH | Crear un departamento y un puesto en *Catálogos* | Aparecen en la lista y en el alta de empleado | ✅ Correcto |
| 4 | RH | Dar de alta un empleado con correo y contraseña | Se guarda y su cuenta puede iniciar sesión | ✅ Correcto |
| 5 | Empleado | Iniciar sesión con la cuenta creada | Abre el panel del empleado con sus datos | ✅ Correcto |
| 6 | Empleado | Pedir un permiso de día de cumpleaños | Llega a RH como *Pendiente* | ✅ Correcto |
| 7 | Empleado | Pedir más días de los disponibles (p. ej. 2 días de cumpleaños) | La app lo impide y avisa | ✅ Correcto |
| 8 | Empleado | Pedir vacaciones sin tener 1 año de antigüedad | La app indica que aún no tiene días | ✅ Correcto |
| 9 | RH | Autorizar la solicitud pendiente | Cambia a *Autorizada* y se descuenta el saldo | ✅ Correcto |
| 10 | Empleado | Revisar la campana de notificaciones | Aparece el aviso de la respuesta de RH | ✅ Correcto |
| 11 | RH | Generar un reporte de solicitudes y exportarlo a Word, Excel y PDF | Se crean y se pueden compartir los 3 archivos | ✅ Correcto |
| 12 | Empleado | Intentar ver datos de otro empleado | Solo ve su propia información (reglas RLS) | ✅ Correcto |
| 13 | Ambos | Cerrar sesión y volver a abrir la app | Pide iniciar sesión de nuevo | ✅ Correcto |

Además, `flutter test` ejecuta las pruebas automáticas de modelos y cálculos (antigüedad, días hábiles, reportes).

## Tecnología

- **App:** Flutter (Dart), `supabase_flutter`, `pdf`, `archive`, `share_plus`, `path_provider`, `shared_preferences`.
- **Base de datos y acceso:** Supabase (PostgreSQL + Supabase Auth + Row Level Security).
- **Función de servidor:** Supabase Edge Function `gestionar-usuarios` (crear y actualizar cuentas de forma segura).
- **`server/`:** prototipo en Node.js con datos de ejemplo en memoria. La app **no** lo usa; sus contraseñas (`admin`, `123`) son de demostración y no dan acceso a nada real.

## Estructura

```
talento_humano/            App Flutter
  lib/main.dart            Inicio y conexión a Supabase
  lib/src/core/            Modelos, lógica de datos y exportación de reportes
  lib/src/features/        Pantallas (inicio de sesión, panel de RH, panel de empleado)
  test/                    Pruebas automáticas
  imagenes/                Logo e íconos
server/                    Prototipo Node.js (no lo usa la app)
```

## Compilar desde el código

Requisitos: Flutter estable y Android SDK.

```
cd talento_humano
flutter pub get
flutter test
flutter build apk --release
```

El APK queda en `talento_humano/build/app/outputs/flutter-apk/app-release.apk`.

Para firmar con la llave de publicación hace falta un archivo local `android/key.properties` que apunta a la llave `.jks`. **Ninguno de los dos está en este repositorio** (están excluidos en `android/.gitignore`); sin ellos, el APK se firma con la llave de pruebas de Flutter.

## Seguridad y privacidad

- La llave de firma, sus contraseñas y la llave de servicio de Supabase **no** se suben al repositorio.
- `main.dart` contiene la llave *publishable* de Supabase. Está diseñada para ir dentro de la app: sin iniciar sesión con una cuenta válida no da acceso a ningún dato, porque cada tabla tiene reglas de acceso por usuario (RLS).
- Las contraseñas las guarda Supabase Auth cifradas; ni RH ni el desarrollador pueden leerlas.
- Cada empleado solo puede ver su propia información; solo RH puede ver y modificar todo.
- Aviso de privacidad: [PRIVACIDAD.md](PRIVACIDAD.md).

## Versiones

| Versión | Cambios |
| --- | --- |
| 1.1.0 | Inicio de sesión con Supabase Auth, contraseñas cifradas y permisos por rol. |
| 1.0.0 | Primera versión publicada: empleados, solicitudes, incidencias, catálogos, calendario, notificaciones y reportes en Word, Excel y PDF. |
