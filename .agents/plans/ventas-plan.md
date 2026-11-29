# [PLAN-006] Registro e historial de ventas

## Metadatos
- ID: PLAN-006
- Specs asociadas: [F-02](../../docs/specs/F-02-registrar-venta.md), [F-10](../../docs/specs/F-10-historial-de-ventas.md), [F-11](../../docs/specs/F-11-mis-ventas.md)
- Responsables: Santiago Sierra (tareas 1, 3 a 6) y Jeanfer Rivera (tarea 2: modelos `Venta` y `DetalleVenta`)
- Rama: `ventas`
- Depende de: PLAN-002, PLAN-003
- Fecha: 2026-11-28
- Estado: READY_FOR_TASKS

## Resumen de la Solución
Una venta se registra con la función SQL `registrar_venta`, que crea la venta, sus detalles y descuenta el inventario en una sola transacción; si un producto no tiene stock suficiente, lanza un error y no guarda nada (AD-06). El número de ticket lo genera la base con una secuencia. El historial y "Mis ventas" se leen con un `select` que trae los detalles, el producto y el nombre del cajero.

## Reutilización Detectada
- Widgets: `TarjetaProducto`, `ItemCarritoTile`, `FilaVenta`, `ModalNF`, `mostrarNotificacion`.
- Modelos: `Venta`, `DetalleVenta`, `ItemCarrito`.

## Impacto por Capa

### Base de datos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `supabase/07_ventas.sql` | crear | Secuencia `venta_numero_seq` desde 1043. `registrar_venta(p_id_tienda bigint, p_items jsonb) returns venta`: por cada item bloquea su fila de inventario (`for update`), valida stock, inserta la venta (`numero_ticket = 'V-' || nextval`, `id_usuario = auth.uid()`), inserta los detalles con el precio actual y descuenta el stock |

### Modelos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `lib/models/venta.dart` | modificar | `fromMap` con sus detalles; campo `String nombreCajero` (desde `usuario(nombre_completo)`) |
| `lib/models/detalle_venta.dart` | modificar | `fromMap` (nombre del producto desde `producto(nombre_producto)`) |
| `lib/models/item_carrito.dart` | modificar | `toMap()` → `{id_producto, cantidad}` para la RPC (va en la tarea 3, con `registrar`) |

### Servicios
| Método de `VentaService` | Descripción |
| :--- | :--- |
| `registrar({idTienda, items})` | `rpc('registrar_venta')`; si falta stock: "No hay existencias suficientes para completar la venta" |
| `listar({idTienda, dia})` | `select('*, detalle_venta(*, producto(nombre_producto)), usuario(nombre_completo)')` con filtros |
| `deUsuario(idUsuario, dia)` | Igual, filtrado por el usuario |
Se elimina `siguienteNumero`, porque el número lo asigna la base.

### Pages, widgets y Screens
| Archivo | Acción | Responsabilidad |
| :--- | :--- | :--- |
| `lib/screens/cajero_screen.dart` | modificar | `_cargar()` con `_cargando` y `_error`; confirmar llama a la RPC, recarga inventario y "Mis ventas"; el aviso muestra el número devuelto |
| `lib/pages/punto_venta_page.dart` | modificar | Ya no muestra el número siguiente antes de confirmar |
| `lib/pages/historial_ventas_page.dart`, `mis_ventas_page.dart`, `lib/widgets/fila_venta.dart` | modificar | Usan `venta.nombreCajero` en vez de `AuthService.nombreDe` |
| `lib/screens/admin_screen.dart` | modificar | Quita la llamada a `AuthService.nombreDe` |

## Diagramas

```mermaid
sequenceDiagram
  actor C as Cajero
  participant S as CajeroScreen
  participant V as VentaService
  participant DB as registrar_venta()
  C->>S: Confirmar venta
  S->>V: registrar(tienda, items)
  V->>DB: rpc(p_items)
  alt stock suficiente
    DB-->>V: venta (V-1043)
    V-->>S: Venta
    S-->>C: "Venta registrada"
  else falta stock
    DB-->>V: error
    V-->>S: ServicioException
    S-->>C: "No se pudo registrar la venta" (carrito intacto)
  end
```

## Estrategia de Pruebas
| Escenario | Prueba | Archivo |
| :--- | :--- | :--- |
| `Venta.fromMap` con detalles y cajero | unit test | `test/models/venta_test.dart` |
| `ItemCarrito` total y `toMap` | unit test | `test/models/item_carrito_test.dart` |
| `TarjetaProducto` con foto, sin foto y agotada, sin `mock_data` | widget test | `test/widgets/tarjeta_producto_test.dart` |
| F-02 (Leche 30 → 27), F-10, F-11 | manual contra Supabase | — |

## Calidad y Riesgos
- Se borra `test/services/venta_service_test.dart` (probaba la versión en memoria).
- Dos cajas vendiendo el último producto a la vez: el `for update` hace que la segunda falle sin guardar nada.
- `nombreCajero` tiene valor por defecto `''` para que el modo en memoria siga compilando hasta el cierre.

## Historial
- 2026-11-28 · Primera versión.
- 2026-11-29 · Los modelos `Venta` y `DetalleVenta` (tarea 2) pasan a Jeanfer Rivera; `ItemCarrito.toMap` pasa a la tarea 3.
- 2026-11-29 · La prueba de `TarjetaProducto` sin datos en memoria (antes en el cierre de TASK-007) pasa a Santiago Sierra como tarea 7.