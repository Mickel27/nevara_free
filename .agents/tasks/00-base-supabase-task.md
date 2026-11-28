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
- [ ] Tarea 1: Dependencias y configuración
- [ ] Tarea 2: Inicializar Supabase en main.dart
- [ ] Tarea 3: Esquema de la base de datos
- [ ] Tarea 4: Políticas RLS
- [ ] Tarea 5: Datos iniciales
- [ ] Tarea 6: Manejo de errores

---

## Desglose Detallado

### - [ ] Tarea 1: Dependencias y configuración
- Dependencias previas: Ninguna
- Archivos: `pubspec.yaml`, `env.example.json` (crear), `.gitignore`, archivos generados de `linux/`, `macos/`, `windows/`
- Acciones:
  - [ ] 1. `flutter pub add supabase_flutter image_picker`.
  - [ ] 2. Crear `env.example.json` con `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` de ejemplo.
  - [ ] 3. Agregar `env.json` al `.gitignore` y crear el `env.json` local con las llaves reales (no se sube).
- Verificación:
  - [ ] `flutter pub get` sin errores.
  - [ ] `git status` no muestra `env.json`.
- Commit: `chore(deps): agrega supabase_flutter, image_picker y env de ejemplo`

---

### - [ ] Tarea 2: Inicializar Supabase en main.dart
- Dependencias previas: Tarea 1
- Archivos: `lib/main.dart`
- Acciones:
  - [ ] 1. Constantes `supabaseUrl` y `supabaseKey` con `String.fromEnvironment`.
  - [ ] 2. `main` async con `WidgetsFlutterBinding.ensureInitialized()` y `Supabase.initialize`.
- Verificación:
  - [ ] `flutter run -d chrome --dart-define-from-file=env.json` abre el login sin errores en consola.
  - [ ] `flutter analyze` sin problemas.
- Commit: `feat(main): inicializa supabase con las llaves de env.json`

---

### - [ ] Tarea 3: Esquema de la base de datos
- Dependencias previas: Ninguna (en paralelo a 1 y 2)
- Archivos: `supabase/01_schema.sql` (crear)
- Acciones:
  - [ ] 1. Crear las 8 tablas de `docs/modelo.md` con los tipos de la sección "Traducción a PostgreSQL".
  - [ ] 2. `usuario.id_usuario uuid primary key references auth.users(id) on delete cascade`; `id_usuario` de `venta` y `reposicion` como `uuid`.
  - [ ] 3. Únicos: `producto.sku`, `usuario.correo`, `venta.numero_ticket`, `inventario (id_tienda, id_producto)`.
  - [ ] 4. Checks: `rol in ('administrador','cajero')`, precios, cantidades y totales `>= 0`.
  - [ ] 5. `create table if not exists` para poder correrlo varias veces.
- Verificación:
  - [ ] Corre sin errores en el SQL Editor de Supabase.
  - [ ] En Table Editor aparecen las 8 tablas con sus columnas.
- Commit: `feat(sql): crea el esquema de la base de datos segun el modelo`

---

### - [ ] Tarea 4: Políticas RLS
- Dependencias previas: Tarea 3
- Archivos: `supabase/02_policies.sql` (crear)
- Acciones:
  - [ ] 1. `enable row level security` en las 8 tablas.
  - [ ] 2. Políticas `to authenticated` de lectura en todas; de escritura donde la app escribe (`producto`, `inventario`, `venta`, `detalle_venta`, `reposicion`).
  - [ ] 3. `drop policy if exists` antes de cada `create policy`.
- Verificación:
  - [ ] Corre sin errores dos veces seguidas.
  - [ ] En Authentication → Policies cada tabla aparece con RLS activo.
- Commit: `feat(sql): activa RLS con politicas para usuarios autenticados`

---

### - [ ] Tarea 5: Datos iniciales
- Dependencias previas: Tarea 3
- Archivos: `supabase/03_seed.sql` (crear)
- Acciones:
  - [ ] 1. 5 tiendas, 7 categorías y los productos P001 a P010 de `lib/data/mock_data.dart`.
  - [ ] 2. Inventario de cada producto en cada tienda con las existencias y mínimos de `mock_data.dart` (Sede Norte con los valores del Figma).
  - [ ] 3. `on conflict do nothing` para poder correrlo varias veces.
- Verificación:
  - [ ] Corre sin errores; `select count(*) from inventario` da 50.
- Commit: `feat(sql): agrega tiendas, categorias, productos e inventario iniciales`

---

### - [ ] Tarea 6: Manejo de errores
- Dependencias previas: Tarea 1
- Archivos: `lib/services/manejo_errores.dart` (crear), `test/services/manejo_errores_test.dart` (crear)
- Acciones:
  - [ ] 1. `String mensajeDeError(Object error)` con casos para `PostgrestException`, `AuthException`, `StorageException` y errores de red.
  - [ ] 2. Mensaje por defecto: "Ocurrió un error inesperado. Intenta de nuevo."
  - [ ] 3. Pruebas de cada caso.
- Verificación:
  - [ ] `flutter test test/services/manejo_errores_test.dart` en verde.
  - [ ] `flutter analyze` sin problemas.
- Commit: `feat(services): agrega el traductor de errores de supabase`

---

Al terminar: pull request de `supabase-base` a `main` y avisar al equipo.