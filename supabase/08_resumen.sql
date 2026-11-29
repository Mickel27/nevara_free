-- 08_resumen.sql
-- Vistas para el resumen de la cadena (F-04). Ejecutar en el SQL Editor despues de 01 a 07.
-- Los totales se calculan en la base de datos para que la app no tenga que traer
-- todas las ventas y todo el inventario.
-- security_invoker = on: la vista se consulta con los permisos de quien la usa,
-- asi respeta las politicas RLS de las tablas (AD-09).
-- Se puede ejecutar varias veces.

-- 1. Ventas agrupadas por tienda y por dia (hora de Colombia)
create or replace view public.ventas_por_dia
with (security_invoker = on) as
select
  v.id_tienda,
  (v.fecha_hora at time zone 'America/Bogota')::date as dia,
  count(*)                                           as cantidad_ventas,
  sum(v.total_venta)                                 as total
from public.venta v
group by v.id_tienda, (v.fecha_hora at time zone 'America/Bogota')::date;

-- 2. Productos activos con existencias iguales o menores a su minimo, por tienda
create or replace view public.productos_bajo_stock
with (security_invoker = on) as
select
  i.id_tienda,
  t.nombre_tienda,
  i.id_producto,
  p.sku,
  p.nombre_producto,
  i.stock_actual,
  i.stock_minimo,
  case when i.stock_actual = 0 then 'agotado' else 'bajo' end as estado
from public.inventario i
join public.producto p on p.id_producto = i.id_producto
join public.tienda   t on t.id_tienda   = i.id_tienda
where p.activo
  and i.stock_actual <= i.stock_minimo;