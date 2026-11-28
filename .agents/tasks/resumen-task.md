# [TASK-007] Resumen de la cadena

## Metadatos
- ID: TASK-007
- Plan asociado: [PLAN-007](../plans/resumen-plan.md)
- Specs asociadas: [F-04](../../docs/specs/F-04-resumen-de-la-cadena.md)
- Responsable: Jeanfer Rivera
- Rama: `resumen` (desde `main` con inventario y ventas mergeados)
- Fecha: 2026-11-28
- Estado general: NOT_STARTED

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [ ] Tarea 1: Vistas del resumen
- [ ] Tarea 2: Modelo Resumen
- [ ] Tarea 3: ResumenService
- [ ] Tarea 4: Dashboard con datos reales
- [ ] Tarea 5: Cierre de la entrega

---

## Desglose Detallado

### - [ ] Tarea 1: Vistas del resumen
- Archivos: `supabase/08_resumen.sql` (crear)
- Acciones:
  - [ ] 1. Vista `ventas_por_dia` (tienda, día, cantidad de ventas, total).
  - [ ] 2. Vista `productos_bajo_stock` (tienda, producto, stock, mínimo, estado), solo productos activos.
  - [ ] 3. `with (security_invoker = on)` en ambas.
- Verificación:
  - [ ] `select * from productos_bajo_stock` muestra Huevos, Tomate, Agua y Pan de Sede Norte.
- Commit: `feat(sql): crea las vistas del resumen de la cadena`

### - [ ] Tarea 2: Modelo Resumen
- Archivos: `lib/models/resumen.dart` (crear), `test/models/resumen_test.dart` (crear)
- Acciones:
  - [ ] 1. Clase `Resumen` con los indicadores, las ventas por día y la lista de bajo stock.
  - [ ] 2. Constructor que arma el resumen a partir de las filas de las vistas.
  - [ ] 3. Pruebas.
- Verificación:
  - [ ] `flutter test test/models/resumen_test.dart` en verde.
- Commit: `feat(models): agrega el modelo Resumen`

### - [ ] Tarea 3: ResumenService
- Archivos: `lib/services/resumen_service.dart` (crear)
- Acciones:
  - [ ] 1. `cargar({String? idTienda})`: lee las vistas, cuenta productos activos y tiendas.
  - [ ] 2. Errores con `mensajeDeError`.
- Verificación:
  - [ ] `flutter analyze` sin problemas.
- Commit: `feat(services): agrega ResumenService`

### - [ ] Tarea 4: Dashboard con datos reales
- Archivos: `lib/pages/dashboard_page.dart`, `lib/widgets/grafico_ventas_semana.dart`, `lib/widgets/tarjeta_estadistica.dart`, `lib/screens/admin_screen.dart`
- Acciones:
  - [ ] 1. `DashboardPage` recibe `Resumen`, `cargando` y `error`.
  - [ ] 2. `AdminScreen` llama a `ResumenService.cargar` al entrar y al cambiar de tienda.
- Verificación:
  - [ ] F-04 CA-1 a CA-6 contra Supabase.
- Commit: `feat(pages): conecta el dashboard con el resumen de Supabase`

### - [ ] Tarea 5: Cierre de la entrega
- Archivos: `lib/services/memoria_datos.dart`, `lib/data/mock_data.dart` (borrar), `README.md`, `AGENTS.md`, `docs/specs/README.md`
- Acciones:
  - [ ] 1. Borrar el modo en memoria y comprobar que nada lo importa.
  - [ ] 2. README: crear el proyecto, scripts 01 a 08 en orden, bucket, `env.json`, cómo correr, cuentas demo.
  - [ ] 3. AGENTS.md con la carpeta `supabase/` y la estructura nueva.
  - [ ] 4. Avance del índice de specs.
- Verificación:
  - [ ] `flutter analyze` y `flutter test` en verde.
  - [ ] Recorrido completo: registro → venta → cerrar app → admin ve el stock descontado → reponer → producto con foto → historial.
- Commit: `chore: elimina el modo en memoria y completa la documentacion`