# [PLAN-003] Autenticación y registro de cajero

## Metadatos
- ID: PLAN-003
- Specs asociadas: [F-01](../../docs/specs/F-01-inicio-de-sesion.md), [F-12](../../docs/specs/F-12-registro-de-cajero.md)
- Responsable: Santiago Samboni
- Rama: `auth`
- Depende de: PLAN-002
- Fecha: 2026-11-28
- Estado: READY_FOR_TASKS

## Resumen de la Solución
`AuthService` deja de comparar contra contraseñas en memoria y usa Supabase Auth. Al registrarse una cuenta, un trigger de la base crea su fila en `usuario` con rol `cajero` (AD-03). Un `AuthGate` decide qué mostrar según haya sesión y según el rol (AD-04), igual que el `auth_gate.dart` de la clase. La sesión se conserva al cerrar y abrir la app (F-01 A3).

## Reutilización Detectada
- Widgets: `CampoTexto`, `BotonNF`, `Selector`, `Logo`, `EstadoError`.
- Modelos: `Usuario`, `Rol`, `Tienda`.
- Servicio: `CatalogoService.tiendas()` para la lista de tiendas del registro.

## Impacto por Capa

### Base de datos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `supabase/04_auth.sql` | crear | Función `crear_usuario_nuevo()` y trigger `after insert on auth.users`: inserta en `usuario` el id, el correo, `nombre_completo` e `id_tienda` de `raw_user_meta_data`, rol `cajero` siempre. Incluye el `update` para volver administrador a la cuenta demo de admin |

### Modelos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `lib/models/usuario.dart` | modificar | `factory Usuario.fromMap(Map<String, dynamic>)` (rol desde texto, `id_tienda` nulo para el admin) |

### Servicios
| Método de `AuthService` | Descripción |
| :--- | :--- |
| `Future<Usuario> iniciarSesion(String correo, String contrasena)` | `signInWithPassword` y luego lee su fila de `usuario`; si `activo` es falso cierra sesión y lanza "Tu cuenta está inactiva" |
| `Future<Usuario> registrar({nombre, correo, contrasena, idTienda})` | `signUp` con `data: {nombre_completo, id_tienda}` y luego lee su fila |
| `Future<Usuario> entrarDemo(Rol rol)` | Inicia sesión con la cuenta demo del rol |
| `Future<Usuario?> cargarUsuarioActual()` | Si hay sesión, lee la fila de `usuario`; si no, `null` |
| `Usuario? get usuarioActual` | Usuario ya cargado |
| `Stream<AuthState> get cambios` | `onAuthStateChange` |
| `Future<void> cerrarSesion()` | `signOut` |
Los errores se traducen con `mensajeDeError` y se lanzan como `ServicioException`.

### Pages y Screens
| Archivo | Acción | Responsabilidad |
| :--- | :--- | :--- |
| `lib/auth_gate.dart` | crear | `StreamBuilder` sobre `cambios`; sin sesión → `LoginScreen`; con sesión → `FutureBuilder` de `cargarUsuarioActual()` → `AdminScreen` o `CajeroScreen` |
| `lib/pages/login_page.dart` | modificar | Enlace "Crear cuenta" (callback `onCrearCuenta`) |
| `lib/screens/login_screen.dart` | modificar | Llama al nuevo `AuthService`; ya no navega con rutas, el `AuthGate` cambia la pantalla |
| `lib/pages/registro_page.dart` | crear | Formulario de F-12 sin Scaffold; recibe tiendas, `cargando`, `error` y `onRegistrar`, `onVolver` |
| `lib/screens/registro_screen.dart` | crear | Scaffold, carga tiendas, llama `registrar` y maneja cargando y error |
| `lib/screens/admin_screen.dart`, `cajero_screen.dart` | modificar | Solo `cerrarSesion` pasa a ser `await` |

### Rutas
- `main.dart`: `home: const AuthGate()` en vez de `initialRoute`.
- `app_routes.dart`: ruta `/registro`.

## Gestión de Estado
La sesión la guarda Supabase; el `AuthGate` reacciona a sus cambios. El formulario de registro guarda su estado en `RegistroScreen`.

## Diagramas

```mermaid
sequenceDiagram
  actor U as Usuario
  participant G as AuthGate
  participant S as AuthService
  participant A as Supabase Auth
  participant DB as tabla usuario
  U->>S: iniciarSesion(correo, contraseña)
  S->>A: signInWithPassword
  A-->>G: onAuthStateChange (signedIn)
  G->>S: cargarUsuarioActual()
  S->>DB: select where id_usuario = auth.uid
  DB-->>G: Usuario(rol)
  G-->>U: AdminScreen o CajeroScreen
```

## Estrategia de Pruebas
| Escenario | Prueba | Archivo |
| :--- | :--- | :--- |
| `Usuario.fromMap` admin sin tienda y cajero con tienda | unit test | `test/models/usuario_test.dart` |
| F-01 CA-1 a CA-6, F-12 CA-1 a CA-5 | manual contra Supabase | — |

## Calidad y Riesgos
- Desactivar "Confirm email" en Supabase para que el registro entre directo.
- Las contraseñas de las cuentas demo son de prueba y se documentan en el README; nunca la secret key.
- Se borra `test/services/auth_service_test.dart` (probaba la versión en memoria).