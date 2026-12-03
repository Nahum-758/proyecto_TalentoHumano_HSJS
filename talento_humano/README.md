# Talento_Humano — Talento Humano del Hospital San José Satélite

App móvil (Flutter + Supabase) para que el área de Recursos Humanos del Hospital San José Satélite gestione empleados, solicitudes de vacaciones y permisos, incidencias y reportes.

**Autor:** Camarillo Solano Ángel Nahúm  
**Versión actual:** 1.1.0 (compilación 2)  
**Plataforma:** Android  
**Identificador:** `mx.utng.talentohumano.hsjs`

---

## Descarga e instalación

| Canal | Enlace |
| --- | --- |
| GitHub Releases | [Última versión](../../releases/latest) — archivo `app-release.apk` |
| Uptodown | *(pega aquí el enlace de la ficha cuando la aprueben)* |

1. Desde tu teléfono Android, abre cualquiera de los dos enlaces y descarga la app.
2. Ábrelo. Si Android lo pide, permite **Instalar apps desconocidas** solo para la app desde la que lo abriste (navegador o Archivos).
3. Si tenías una versión de prueba anterior, desinstálala primero.
4. Inicia sesión con el correo y la contraseña que te dio Recursos Humanos. No hay registro público.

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