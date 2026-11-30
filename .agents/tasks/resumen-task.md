# [TASK-007] Resumen de la cadena

## Metadatos
- ID: TASK-007
- Plan asociado: [PLAN-007](../plans/resumen-plan.md)
- Specs asociadas: [F-04](../../docs/specs/F-04-resumen-de-la-cadena.md)
- Responsable: Jeanfer Rivera
- Rama: `resumen` (desde `main` con base, auth y catálogo mergeados)
- Fecha: 2026-11-28
- Estado general: EN PROGRESO

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [x] Tarea 1: Vistas del resumen
- [x] Tarea 2: Modelo Resumen
- [x] Tarea 3: ResumenService
- [x] Tarea 4: Dashboard con datos reales
- [x] Tarea 5: Cierre de la entrega

---

## Desglose Detallado

### - [x] Tarea 1: Vistas del resumen
- Archivos: `supabase/08_resumen.sql` (crear)
- Acciones:
  - [x] 1. Vista `ventas_por_dia` (tienda, día, cantidad de ventas, total).
  - [x] 2. Vista `productos_bajo_stock` (tienda, producto, stock, mínimo, estado), solo productos activos.
  - [x] 3. `with (security_invoker = on)` en ambas.
- Verificación:
  - [x] `select * from productos_bajo_stock` muestra Huevos, Tomate, Agua y Pan de Sede Norte.
- Commit: `feat(sql): crea las vistas del resumen de la cadena`

### - [x] Tarea 2: Modelo Resumen
- Archivos: `lib/models/resumen.dart` (crear), `test/models/resumen_test.dart` (crear)
- Acciones:
  - [x] 1. Clase `Resumen` con los indicadores, las ventas por día y la lista de bajo stock.
  - [x] 2. Constructor que arma el resumen a partir de las filas de las vistas.
  - [x] 3. Pruebas.
- Verificación:
  - [x] `flutter test test/models/resumen_test.dart` en verde.
- Commit: `feat(models): agrega el modelo Resumen`

### - [x] Tarea 3: ResumenService
- Archivos: `lib/services/resumen_service.dart` (crear)
- Acciones:
  - [x] 1. `cargar({String? idTienda})`: lee las vistas, cuenta productos activos y tiendas.
  - [x] 2. Errores con `mensajeDeError`.
- Verificación:
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(services): agrega ResumenService`

### - [x] Tarea 4: Dashboard con datos reales
- Archivos: `lib/pages/dashboard_page.dart`, `lib/widgets/grafico_ventas_semana.dart`, `lib/widgets/tarjeta_estadistica.dart`, `lib/screens/admin_screen.dart`, `lib/models/resumen.dart`, `lib/services/resumen_service.dart`, `test/models/resumen_test.dart`
- Acciones:
  - [x] 1. `DashboardPage` recibe `Resumen`, `cargando` y `error`; deja de calcular en `build`; `EstadoError` con reintentar.
  - [x] 2. `TarjetaEstadistica` con `cargando` ("—" y "Cargando…"); `GraficoVentasSemana` recibe los días del `Resumen` y muestra la variación.
  - [x] 3. `Resumen` con la variación frente a la semana anterior (14 días en `ResumenService`) y sus pruebas.
  - [x] 4. `AdminScreen` llama a `ResumenService.cargar` al entrar, al cambiar de tienda y después de cada acción.
- Verificación:
  - [x] `flutter analyze` sin problemas y `flutter test test/models/resumen_test.dart` en verde.
  - [x] F-04 CA-1 a CA-6 contra Supabase (las ventas salen en $0 hasta que exista `registrar_venta`).
- Commit: `feat(pages): conecta el dashboard con el resumen de Supabase`

### - [x] Tarea 5: Cierre de la entrega
- Archivos: `lib/services/memoria_datos.dart`, `lib/data/mock_data.dart` (borrar), `lib/services/auth_service.dart`, `README.md`, `AGENTS.md`, `docs/specs/README.md`
- Nota: la prueba de `TarjetaProducto` sin `mock_data` la hace Santiago Sierra (TASK-006, tarea 7). Los puntos 2 a 4 de documentación los reparte el equipo.
- Acciones:
  - [x] 1. Quitar `AuthService.nombreDe` y el import de `memoria_datos.dart`; borrar el modo en memoria y comprobar que nada lo importa.
  - [x] 2. README: crear el proyecto, scripts 01 a 08 en orden, bucket, `env.json`, cómo correr, cuentas demo.
  - [x] 3. AGENTS.md con la carpeta `supabase/` y la estructura nueva.
  - [x] 4. Avance del índice de specs.
- Verificación:
  - [x] `flutter analyze` y `flutter test` en verde.
  - [x] Recorrido completo: registro → venta → cerrar app → admin ve el stock descontado → reponer → producto con foto → historial.
- Commit: `chore: elimina el modo en memoria y completa la documentacion`