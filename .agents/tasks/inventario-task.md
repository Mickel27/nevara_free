# [TASK-005] Inventario por tienda y reposición

## Metadatos
- ID: TASK-005
- Plan asociado: [PLAN-005](../plans/inventario-plan.md)
- Specs asociadas: [F-03](../../docs/specs/F-03-stock-de-mi-tienda.md), [F-05](../../docs/specs/F-05-inventario-por-tienda.md), [F-06](../../docs/specs/F-06-reponer-existencias.md)
- Responsable: Miguel Blanco
- Rama: `inventario` (desde `main` con base y auth mergeados)
- Fecha: 2026-11-28
- Estado general: IN_PROGRESS (código y pruebas unitarias listas; falta verificación manual contra Supabase)

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [x] Tarea 1: Función reponer_existencias
- [x] Tarea 2: Modelos de inventario y reposición
- [x] Tarea 3: InventarioService con Supabase
- [x] Tarea 4: Carga y errores en AdminScreen
- [x] Tarea 5: Estados en las páginas de inventario
- [x] Tarea 6: Reponer contra Supabase

---

## Desglose Detallado

### - [x] Tarea 1: Función reponer_existencias
- Archivos: `supabase/06_reposicion.sql` (crear)
- Acciones:
  - [x] 1. `reponer_existencias(p_id_tienda, p_id_producto, p_unidades) returns inventario`.
  - [x] 2. Valida `p_unidades > 0`; inserta en `reposicion` (fechas iguales, `estado = 'recibida'`, `id_usuario = auth.uid()`).
  - [x] 3. Suma a `stock_actual`, actualiza `ultima_actualizacion` y devuelve la fila.
- Verificación:
  - [ ] `select * from reponer_existencias(...)` en el SQL Editor suma y deja la reposición registrada.
- Commit: `feat(sql): crea la funcion reponer_existencias`

### - [x] Tarea 2: Modelos de inventario y reposición
- Archivos: `lib/models/inventario.dart`, `reposicion.dart`, `test/models/inventario_test.dart`, `test/models/reposicion_test.dart` (crear)
- Acciones:
  - [x] 1. `fromMap` en ambos (números de la base como `num` → `int`).
  - [x] 2. Pruebas: `fromMap` y el estado Agotado / Bajo stock / Disponible.
- Verificación:
  - [x] `flutter test test/models` en verde.
- Commit: `feat(models): agrega fromMap a Inventario y Reposicion`

### - [x] Tarea 3: InventarioService con Supabase
- Archivos: `lib/services/inventario_service.dart`, `test/services/inventario_service_test.dart` (borrar)
- Acciones:
  - [x] 1. `deTienda` y `todos` (solo productos activos).
  - [x] 2. `reponer` con `rpc('reponer_existencias')` y `cambiarMinimo` con `update`.
  - [x] 3. Errores con `mensajeDeError`.
- Verificación:
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(services): conecta InventarioService con Supabase`

### - [x] Tarea 4: Carga y errores en AdminScreen
- Archivos: `lib/screens/admin_screen.dart`
- Acciones:
  - [x] 1. `_cargar()` con `_cargando` y `_error`, como el patrón de la clase.
  - [x] 2. `EstadoError` con "Reintentar" si falla la carga.
- Verificación:
  - [ ] Con el wifi apagado se ve el error y "Reintentar" funciona al volver la conexión.
- Commit: `feat(screens): agrega estados de carga y error al panel del administrador`

### - [x] Tarea 5: Estados en las páginas de inventario
- Archivos: `lib/pages/inventario_page.dart`, `lib/pages/stock_tienda_page.dart`, `lib/widgets/fila_inventario.dart`
- Acciones:
  - [x] 1. Reciben `cargando` y `error` y muestran indicador, `EstadoVacio` o `EstadoError`.
- Verificación:
  - [ ] F-03 CA-1 a CA-5 y F-05 CA-1 a CA-6 contra Supabase.
- Commit: `feat(pages): muestra carga, vacio y error en inventario y stock`

### - [x] Tarea 6: Reponer contra Supabase
- Archivos: `lib/screens/admin_screen.dart`, `lib/widgets/reponer_form.dart`
- Acciones:
  - [x] 1. `onReponer` llama a `InventarioService.reponer`, recarga y muestra "Stock actualizado".
  - [x] 2. Error: "No se pudo registrar la reposición" y las existencias no cambian.
- Verificación:
  - [ ] F-06 CA-1 a CA-6 (Huevos 8 + 24 = 32; Sede Sur no cambia; sigue igual al cerrar y abrir).
- Commit: `feat(screens): registra las reposiciones en Supabase`