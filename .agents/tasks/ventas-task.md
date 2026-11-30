# [TASK-006] Registro e historial de ventas

## Metadatos
- ID: TASK-006
- Plan asociado: [PLAN-006](../plans/ventas-plan.md)
- Specs asociadas: [F-02](../../docs/specs/F-02-registrar-venta.md), [F-10](../../docs/specs/F-10-historial-de-ventas.md), [F-11](../../docs/specs/F-11-mis-ventas.md)
- Responsables: Santiago Sierra (tareas 1, 3 a 7) y Jeanfer Rivera (tarea 2)
- Rama: `ventas` (desde `main` con base y auth mergeados)
- Fecha: 2026-11-28
- Estado general: IN_PROGRESS

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [x] Tarea 1: Función registrar_venta
- [x] Tarea 2: Modelos de venta
- [x] Tarea 3: VentaService con Supabase
- [ ] Tarea 4: Carga y errores en CajeroScreen
- [ ] Tarea 5: Confirmar venta contra Supabase
- [ ] Tarea 6: Historial y Mis ventas con el cajero real
- [ ] Tarea 7: Prueba de TarjetaProducto sin datos en memoria

---

## Desglose Detallado

### - [x] Tarea 1: Función registrar_venta
- Archivos: `supabase/07_ventas.sql` (crear)
- Acciones:
  - [x] 1. Secuencia `venta_numero_seq` que empieza en 1043.
  - [x] 2. `registrar_venta(p_id_tienda bigint, p_items jsonb) returns venta`: bloquea cada fila de inventario (`for update`), valida stock y lanza error si no alcanza.
  - [x] 3. Inserta la venta (`'V-' || nextval`, `id_usuario = auth.uid()`), los detalles con el precio actual y descuenta el stock.
- Verificación:
  - [x] En el SQL Editor una venta válida descuenta el stock y una sin stock no guarda nada.
- Commit: `feat(sql): crea la funcion registrar_venta`

### - [x] Tarea 2: Modelos de venta
- Responsable: Jeanfer Rivera
- Archivos: `lib/models/venta.dart`, `detalle_venta.dart`, `test/models/venta_test.dart` (crear)
- Acciones:
  - [x] 1. `Venta.fromMap` con detalles y `nombreCajero` (del join `usuario(nombre_completo)`); fecha UTC → hora local.
  - [x] 2. `DetalleVenta.fromMap` (nombre del join `producto(nombre_producto)`; números de la base `num` → `int`).
  - [x] 3. Pruebas: venta con tres detalles (F-02 CA-3), fecha local y venta sin detalles.
- Verificación:
  - [x] `flutter test test/models` en verde.
- Commit: `feat(models): agrega fromMap a Venta y DetalleVenta`

### - [x] Tarea 3: VentaService con Supabase
- Archivos: `lib/services/venta_service.dart`, `lib/models/item_carrito.dart`, `test/models/item_carrito_test.dart`, `test/services/venta_service_test.dart` (borrar)
- Acciones:
  - [x] 0. `ItemCarrito.toMap()` → `{id_producto, cantidad}` y su prueba.
  - [x] 1. `registrar` con `rpc('registrar_venta')`; sin stock → "No hay existencias suficientes para completar la venta".
  - [x] 2. `listar` y `deUsuario` con detalles, producto y cajero.
  - [x] 3. Quitar `siguienteNumero`.
- Verificación:
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(services): conecta VentaService con Supabase`

### - [ ] Tarea 4: Carga y errores en CajeroScreen
- Archivos: `lib/screens/cajero_screen.dart`
- Acciones:
  - [ ] 1. `_cargar()` con `_cargando` y `_error`; `EstadoError` con "Reintentar".
- Verificación:
  - [ ] Con el wifi apagado se ve el error y "Reintentar" funciona.
- Commit: `feat(screens): agrega estados de carga y error al panel del cajero`

### - [ ] Tarea 5: Confirmar venta contra Supabase
- Archivos: `lib/screens/cajero_screen.dart`, `lib/pages/punto_venta_page.dart`
- Acciones:
  - [ ] 1. Confirmar llama a `registrar`, recarga inventario y "Mis ventas" y muestra el número devuelto.
  - [ ] 2. Error: "No se pudo registrar la venta" y el carrito se conserva.
- Verificación:
  - [ ] F-02 CA-1 a CA-10 (Leche 30 → 27; sigue así al cerrar y abrir).
- Commit: `feat(screens): registra las ventas en Supabase`

### - [ ] Tarea 6: Historial y Mis ventas con el cajero real
- Archivos: `lib/pages/historial_ventas_page.dart`, `lib/pages/mis_ventas_page.dart`, `lib/widgets/fila_venta.dart`, `lib/screens/admin_screen.dart`
- Acciones:
  - [ ] 1. Usar `venta.nombreCajero` en vez de `AuthService.nombreDe`.
- Verificación:
  - [ ] F-10 CA-1 a CA-5 y F-11 CA-1 a CA-4 contra Supabase.
- Commit: `feat(pages): muestra el historial y mis ventas desde Supabase`

### - [ ] Tarea 7: Prueba de TarjetaProducto sin datos en memoria
- Archivos: `test/widgets/tarjeta_producto_test.dart`
- Acciones:
  - [ ] 1. Crear el `Producto` dentro de la prueba en vez de usar `lib/data/mock_data.dart`, que se borra en el cierre.
  - [ ] 2. Casos: producto con foto (`urlFoto`), sin foto (muestra el ícono) y agotado (no se puede agregar).
- Verificación:
  - [ ] `flutter test test/widgets/tarjeta_producto_test.dart` en verde y el archivo no importa `mock_data.dart`.
- Commit: `test(widgets): prueba la tarjeta de producto sin datos en memoria`
