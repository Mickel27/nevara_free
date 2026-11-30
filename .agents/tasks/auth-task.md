# [TASK-003] Autenticación y registro de cajero

## Metadatos
- ID: TASK-003
- Plan asociado: [PLAN-003](../plans/auth-plan.md)
- Specs asociadas: [F-01](../../docs/specs/F-01-inicio-de-sesion.md), [F-12](../../docs/specs/F-12-registro-de-cajero.md)
- Responsable: Santiago Samboni
- Rama: `auth` (desde `main` con la base ya mergeada)
- Fecha: 2026-11-28
- Estado general: IN_PROGRESS

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [x] Tarea 1: Trigger de usuario nuevo
- [x] Tarea 2: Usuario.fromMap
- [x] Tarea 3: AuthService con Supabase Auth
- [x] Tarea 4: AuthGate
- [x] Tarea 5: Inicio de sesión real
- [x] Tarea 6: Registro de cajero
- [x] Tarea 7: Cerrar sesión y limpieza

---

## Desglose Detallado

### - [x] Tarea 1: Trigger de usuario nuevo
- Archivos: `supabase/04_auth.sql` (crear)
- Acciones:
  - [x] 1. Función `crear_usuario_nuevo()` (`security definer`) que inserta en `usuario` el id, el correo, `nombre_completo` e `id_tienda` de `raw_user_meta_data`, con rol `cajero`.
  - [x] 2. Trigger `after insert on auth.users`.
  - [x] 3. Comentario con los pasos para crear las cuentas demo en Authentication y los `insert` que les crean su fila en `usuario` (admin sin tienda, cajero de Sede Norte).
- Verificación:
  - [x] Las cuentas demo aparecen en `usuario` con su rol; el trigger con tienda se prueba en la Tarea 6.
- Commit: `feat(sql): crea el trigger que registra el usuario al crear la cuenta`

### - [x] Tarea 2: Usuario.fromMap
- Archivos: `lib/models/usuario.dart`, `test/models/usuario_test.dart` (crear)
- Acciones:
  - [x] 1. `factory Usuario.fromMap`: rol desde texto, `id_tienda` nulo para el admin, ids como `String`.
  - [x] 2. Pruebas: admin sin tienda y cajero con tienda.
- Verificación:
  - [x] `flutter test test/models/usuario_test.dart` en verde.
- Commit: `feat(models): agrega fromMap a Usuario`

### - [x] Tarea 3: AuthService con Supabase Auth
- Archivos: `lib/services/auth_service.dart`, `test/services/auth_service_test.dart` (borrar)
- Acciones:
  - [x] 1. `iniciarSesion`, `registrar`, `entrarDemo`, `cargarUsuarioActual`, `cambios` y `cerrarSesion` según el plan.
  - [x] 2. Errores con `mensajeDeError` lanzados como `ServicioException`.
  - [x] 3. Usuario inactivo: cerrar sesión y lanzar "Tu cuenta está inactiva".
- Verificación:
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(services): conecta AuthService con Supabase Auth`

### - [x] Tarea 4: AuthGate
- Archivos: `lib/auth_gate.dart` (crear), `lib/main.dart`
- Acciones:
  - [x] 1. `StreamBuilder` sobre `AuthService.cambios`: sin sesión → `LoginScreen`.
  - [x] 2. Con sesión → `FutureBuilder` de `cargarUsuarioActual()` → `AdminScreen` o `CajeroScreen`, con indicador de carga.
  - [x] 3. `main.dart`: `home: const AuthGate()`.
- Verificación:
  - [x] F-01 CA-6: cerrar el navegador sin cerrar sesión y volver a abrir entra directo.
- Commit: `feat(auth): agrega AuthGate para decidir la pantalla segun la sesion y el rol`

### - [x] Tarea 5: Inicio de sesión real
- Archivos: `lib/screens/login_screen.dart`, `lib/pages/login_page.dart`
- Acciones:
  - [x] 1. `LoginScreen` usa el nuevo `AuthService` y ya no navega con rutas.
  - [x] 2. Botones demo con las cuentas demo de Auth.
  - [x] 3. Enlace "Crear cuenta" en `LoginPage`.
- Verificación:
  - [x] F-01 CA-1 a CA-4 contra Supabase.
- Commit: `feat(auth): conecta el inicio de sesion con Supabase`

### - [x] Tarea 6: Registro de cajero
- Archivos: `lib/pages/registro_page.dart`, `lib/screens/registro_screen.dart` (crear), `lib/routes/app_routes.dart`
- Acciones:
  - [x] 1. `RegistroPage` sin Scaffold con nombre, correo, contraseña, confirmación y tienda.
  - [x] 2. `RegistroScreen` carga tiendas, valida, llama `registrar` y maneja cargando y error.
  - [x] 3. Ruta `/registro`.
- Verificación:
  - [x] F-12 CA-1 a CA-5 contra Supabase.
- Commit: `feat(auth): agrega la pantalla de registro de cajero`

### - [x] Tarea 7: Cerrar sesión y limpieza
- Archivos: `lib/screens/admin_screen.dart`, `lib/screens/cajero_screen.dart`
- Acciones:
  - [x] 1. `cerrarSesion` con `await`; el `AuthGate` vuelve al login.
- Verificación:
  - [x] F-01 CA-5: cerrar sesión y "atrás" no vuelve a la app.
  - [x] `flutter analyze` sin problemas.
- Commit: `fix(auth): cierra sesion con Supabase desde admin y cajero`