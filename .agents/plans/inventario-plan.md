# [PLAN-005] Inventario por tienda y reposición

## Metadatos
- ID: PLAN-005
- Specs asociadas: [F-03](../../docs/specs/F-03-stock-de-mi-tienda.md), [F-05](../../docs/specs/F-05-inventario-por-tienda.md), [F-06](../../docs/specs/F-06-reponer-existencias.md)
- Responsable: Miguel Blanco
- Rama: `inventario`
- Depende de: PLAN-002, PLAN-003
- Fecha: 2026-11-28
- Estado: READY_FOR_TASKS

## Resumen de la Solución
`InventarioService` lee el inventario de Supabase. La reposición se hace con la función SQL `reponer_existencias`, que inserta la reposición y suma al inventario en una sola transacción (AD-05). `AdminScreen` carga sus datos con estados de cargando y error, siguiendo el patrón `_loading` / `_error` de la clase.

## Reutilización Detectada
- Widgets: `FilaInventario`, `ReponerForm`, `Paginador`, `EstadoVacio`, `EstadoError`, `EtiquetaEstado`.
- Modelos: `Inventario` (con su getter `estado`), `Reposicion`.

## Impacto por Capa

### Base de datos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `supabase/06_reposicion.sql` | crear | `reponer_existencias(p_id_tienda bigint, p_id_producto bigint, p_unidades numeric) returns inventario`: valida unidades > 0, inserta en `reposicion` (fechas iguales, `estado = 'recibida'`, `id_usuario = auth.uid()`), suma a `stock_actual`, actualiza `ultima_actualizacion` y devuelve la fila |

### Modelos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `lib/models/inventario.dart` | modificar | `fromMap` (`stock_actual`, `stock_minimo` como `num` → `int`) |
| `lib/models/reposicion.dart` | modificar | `fromMap` |

### Servicios
| Método de `InventarioService` | Descripción |
| :--- | :--- |
| `deTienda(String idTienda)` | Inventario de una tienda, solo productos activos (`producto!inner(activo)`) |
| `todos()` | Inventario de todas las tiendas, solo productos activos |
| `reponer({idTienda, idProducto, unidades})` | `rpc('reponer_existencias', params: ...)` y devuelve el `Inventario` actualizado |
| `cambiarMinimo({idTienda, idProducto, minimo})` | `update stock_minimo` |
Los errores se traducen con `errorDeServicio` de `manejo_errores.dart`.

### Pages, widgets y Screens
| Archivo | Acción | Responsabilidad |
| :--- | :--- | :--- |
| `lib/screens/admin_screen.dart` | modificar | `_cargar()` con `_cargando` y `_error`; muestra `EstadoError` con reintentar; `onReponer` llama a la RPC y recarga |
| `lib/pages/inventario_page.dart`, `stock_tienda_page.dart` | modificar | Reciben `cargando` y `error` y muestran el estado correspondiente |
| `lib/widgets/reponer_form.dart`, `fila_inventario.dart` | modificar | Ajustes para los datos reales (sin cambiar su API pública) |

## Diagramas

```mermaid
sequenceDiagram
  actor A as Administrador
  participant S as AdminScreen
  participant I as InventarioService
  participant DB as reponer_existencias()
  A->>S: Registrar reposición (24 u.)
  S->>I: reponer(tienda, producto, 24)
  I->>DB: rpc
  DB->>DB: insert reposicion + update inventario
  DB-->>I: fila de inventario
  I-->>S: Inventario
  S-->>A: "Stock actualizado"
```

## Estrategia de Pruebas
| Escenario | Prueba | Archivo |
| :--- | :--- | :--- |
| `Inventario.fromMap` y su estado | unit test | `test/models/inventario_test.dart` |
| `Reposicion.fromMap` | unit test | `test/models/reposicion_test.dart` |
| F-03, F-05, F-06 (Huevos 8 + 24 = 32; Sede Sur no cambia) | manual contra Supabase | — |

## Calidad y Riesgos
- Se borra `test/services/inventario_service_test.dart` (probaba la versión en memoria).
- `admin_screen.dart` también lo tocan PLAN-003 y PLAN-004: merge en orden auth → inventario → catálogo.