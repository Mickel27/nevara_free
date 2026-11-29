---
documento: modelo
proyecto: NevaraFresh
version: 0.2.0
fecha: 2026-11-28
---

# Modelo de datos · NevaraFresh

Versión en texto del modelo relacional (MR) del equipo. Es la referencia para la base de datos en Supabase (`supabase/01_schema.sql`) y para los modelos de la app (`lib/models/`).

## Entidades

- **Tienda**: id_tienda, nombre_tienda, ciudad, direccion, telefono, estado.
- **Usuario**: id_usuario, id_tienda, nombre_completo, correo (único), rol (`administrador` o `cajero`), activo.
- **Categoria**: id_categoria, nombre_categoria, descripcion.
- **Producto**: id_producto, id_categoria, sku (único, por ejemplo `P001`), nombre_producto, descripcion, precio_base, unidad_medida, es_perecedero, activo, foto_path.
- **Inventario**: id_inventario, id_tienda, id_producto, stock_actual, stock_minimo, stock_maximo, ultima_actualizacion. La pareja (id_tienda, id_producto) es única: un producto tiene una sola fila de existencias por tienda.
- **Venta**: id_venta, id_tienda, id_usuario, numero_ticket (único, por ejemplo `V-1043`), fecha_hora, total_venta, metodo_pago.
- **Detalle_venta**: id_detalle_venta, id_venta, id_producto, cantidad, precio_unitario, subtotal, descuento.
- **Reposicion**: id_reposicion, id_tienda, id_producto, id_usuario, fecha_solicitud, fecha_entrega, cantidad_solicitada, cantidad_recibida, estado.

## Relaciones

- Una tienda tiene muchos usuarios, muchas filas de inventario, muchas ventas y muchas reposiciones.
- Una categoría tiene muchos productos.
- Un producto tiene una fila de inventario por tienda y aparece en muchos detalles de venta y reposiciones.
- Una venta tiene uno o más detalles de venta y la registra un usuario.
- Cada usuario corresponde a una cuenta de Supabase Auth (`auth.users`).

## Ajustes para la primera versión

- **Usuario**: `id_usuario` es el identificador de la cuenta con que el usuario inicia sesión (Supabase Auth), para que la persona tenga una sola identidad. Por eso su tipo es `uuid` y no un número consecutivo.
- **Usuario**: el administrador no pertenece a una tienda, así que `id_tienda` puede quedar vacío cuando el rol es `administrador`. Para un cajero es obligatorio.
- **Venta** y **Reposicion**: como `id_usuario` apunta a Usuario, también es `uuid`.
- **Reposicion**: como la reposición es de un solo paso, cada fila se guarda con `fecha_solicitud` = `fecha_entrega`, `cantidad_solicitada` = `cantidad_recibida` y `estado` = `recibida`.
- **Venta** y **Detalle_venta**: `metodo_pago` y `descuento` quedan vacíos; no se usan en la primera versión.
- **Venta**: `numero_ticket` es único, para que dos ventas no compartan ticket.
- **Inventario**: `stock_maximo` no se usa en la primera versión.
- **Producto**: se agrega `activo`. Eliminar un producto lo marca como inactivo en vez de borrarlo, para que las ventas que ya lo tienen sigan en el historial.
- **Producto**: se agrega `foto_path`, la ruta de la foto del producto dentro del bucket `productos` de Supabase Storage. Puede quedar vacío si el producto no tiene foto.
- **Estado de un producto en una tienda**: Agotado si `stock_actual` = 0; Bajo stock si `stock_actual` ≤ `stock_minimo`; Disponible en otro caso.

## Traducción a PostgreSQL (Supabase)

El MR se diseñó en Oracle Data Modeler, con tipos de Oracle. Supabase usa PostgreSQL, así que los tipos se traducen así; las tablas, columnas, llaves y relaciones son las mismas del MR.

| Tipo en el MR (Oracle) | Uso | Tipo en Supabase (PostgreSQL) |
| --- | --- | --- |
| `NUMBER` (llave primaria) | id de cada tabla | `bigint generated always as identity` |
| `NUMBER` (id_usuario) | identidad del usuario | `uuid` que referencia `auth.users(id)` |
| `VARCHAR2(n)` | textos | `varchar(n)` |
| `NUMBER(1)` | activo, es_perecedero | `boolean` |
| `NUMBER(10,2)` / `NUMBER(12,2)` | precios, cantidades, totales | `numeric(10,2)` / `numeric(12,2)` |
| `TIMESTAMP` | fechas | `timestamptz` |

Restricciones que se implementan en la base de datos:

- Llaves primarias y foráneas del MR.
- Únicos: `producto.sku`, `usuario.correo`, `venta.numero_ticket`, `categoria.nombre_categoria` y la pareja `inventario (id_tienda, id_producto)`.
- `usuario.rol` solo admite `administrador` o `cajero`.
- Precios, cantidades, subtotales y totales no pueden ser negativos.

## Historial

- 0.2.0 · 2026-11-28 · Ajustes para Supabase: `id_usuario` como `uuid` de Auth, `id_tienda` opcional para el administrador, `foto_path` en Producto, `numero_ticket` único y traducción de tipos de Oracle a PostgreSQL.
- 0.2.1 · 2026-11-28 · `categoria.nombre_categoria` único, para que no haya dos categorías con el mismo nombre.
- 0.1.0 · 2026-11-07 · Primera versión, a partir del MER.