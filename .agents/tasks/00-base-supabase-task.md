# [TASK-002] Base de Supabase

## Metadatos
- ID: TASK-002
- Plan asociado: [PLAN-002](../plans/00-base-supabase-plan.md)
- Specs asociadas: F-01 a F-13 ([índice](../../docs/specs/README.md))
- Responsable: Jeanfer Rivera
- Rama: `supabase-base`
- Fecha: 2026-11-28

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [x] Tarea 1: Dependencias y configuración
- [x] Tarea 2: Inicializar Supabase en main.dart
- [x] Tarea 3: Esquema de la base de datos
- [x] Tarea 4: Políticas RLS
- [x] Tarea 5: Datos iniciales
- [x] Tarea 6: Manejo de errores

---

## Desglose Detallado

### - [x] Tarea 1: Dependencias y configuración
- Dependencias previas: Ninguna
- Archivos: `pubspec.yaml`, `env.example.json` (crear), `.gitignore`, archivos generados de `linux/`, `macos/`, `windows/`
- Acciones:
  - [x] 1. `flutter pub add supabase_flutter image_picker`.
  - [x] 2. Crear `env.example.json` con `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` de ejemplo.
  - [x] 3. Agregar `env.json` al `.gitignore` y crear el `env.json` local con las llaves reales (no se sube).
- Verificación:
  - [x] `flutter pub get` sin errores.
  - [x] `git status` no muestra `env.json`.
- Commit: `chore(deps): agrega supabase_flutter, image_picker y env de ejemplo`

---

### - [x] Tarea 2: Inicializar Supabase en main.dart
- Dependencias previas: Tarea 1
- Archivos: `lib/main.dart`
- Acciones:
  - [x] 1. Constantes `supabaseUrl` y `supabaseKey` con `String.fromEnvironment`.
  - [x] 2. `main` async con `WidgetsFlutterBinding.ensureInitialized()` y `Supabase.initialize`.
- Verificación:
  - [x] `flutter run -d chrome --dart-define-from-file=env.json` abre el login sin errores en consola.
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(main): inicializa supabase con las llaves de env.json`

---

### - [x] Tarea 3: Esquema de la base de datos
- Dependencias previas: Ninguna (en paralelo a 1 y 2)
- Archivos: `supabase/01_schema.sql` (crear)
- Acciones:
  - [x] 1. Crear las 8 tablas de `docs/modelo.md` con los tipos de la sección "Traducción a PostgreSQL".
  - [x] 2. `usuario.id_usuario uuid primary key references auth.users(id) on delete cascade`; `id_usuario` de `venta` y `reposicion` como `uuid`.
  - [x] 3. Únicos: `producto.sku`, `usuario.correo`, `venta.numero_ticket`, `inventario (id_tienda, id_producto)`.
  - [x] 4. Checks: `rol in ('administrador','cajero')`, precios, cantidades y totales `>= 0`.
  - [x] 5. `create table if not exists` para poder correrlo varias veces.
- Verificación:
  - [x] Corre sin errores en el SQL Editor de Supabase.
  - [x] En Table Editor aparecen las 8 tablas con sus columnas.
- Commit: `feat(sql): crea el esquema de la base de datos segun el modelo`

---

### - [x] Tarea 4: Políticas RLS
- Dependencias previas: Tarea 3
- Archivos: `supabase/02_policies.sql` (crear)
- Acciones:
  - [x] 1. `enable row level security` en las 8 tablas.
  - [x] 2. Políticas `to authenticated` de lectura en todas; de escritura donde la app escribe (`producto`, `inventario`, `venta`, `detalle_venta`, `reposicion`).
  - [x] 3. `drop policy if exists` antes de cada `create policy`.
- Verificación:
  - [x] Corre sin errores dos veces seguidas.
  - [x] En Authentication → Policies cada tabla aparece con RLS activo.
- Commit: `feat(sql): activa RLS con politicas para usuarios autenticados`

---

### - [x] Tarea 5: Datos iniciales
- Dependencias previas: Tarea 3
- Archivos: `supabase/03_seed.sql` (crear)
- Acciones:
  - [x] 1. 5 tiendas, 7 categorías y los productos P001 a P010 de `lib/data/mock_data.dart`.
  - [x] 2. Inventario de cada producto en cada tienda con las existencias y mínimos de `mock_data.dart` (Sede Norte con los valores del Figma).
  - [x] 3. `on conflict do nothing` para poder correrlo varias veces.
- Verificación:
  - [x] Corre sin errores; `select count(*) from inventario` da 50.
- Commit: `feat(sql): agrega tiendas, categorias, productos e inventario iniciales`

---

### - [x] Tarea 6: Manejo de errores
- Dependencias previas: Tarea 1
- Archivos: `lib/services/manejo_errores.dart` (crear), `test/services/manejo_errores_test.dart` (crear)
- Acciones:
  - [x] 1. `String mensajeDeError(Object error)` con casos para `PostgrestException`, `AuthException`, `StorageException` y errores de red.
  - [x] 2. Mensaje por defecto: "Ocurrió un error inesperado. Intenta de nuevo."
  - [x] 3. Pruebas de cada caso.
- Verificación:
  - [x] `flutter test test/services/manejo_errores_test.dart` en verde.
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(services): agrega el traductor de errores de supabase`

---

Al terminar: pull request de `supabase-base` a `main` y avisar al equipo.