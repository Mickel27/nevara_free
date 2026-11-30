-- 07_ventas.sql
-- Registro de ventas (F-02, AD-06). Ejecutar en el SQL Editor despues de 01 a 05
-- (no depende de 06_reposicion.sql).
-- La venta, sus detalles y el descuento de existencias se guardan juntos: la
-- funcion corre en una sola transaccion y, si algo falla (por ejemplo, otra caja
-- vendio las ultimas unidades), no se guarda nada.
-- Se puede ejecutar varias veces.

-- 1. Numero de ticket: V-1043, V-1044... (sigue despues de las ventas del prototipo)
create sequence if not exists public.venta_numero_seq start with 1043;

-- 2. registrar_venta(p_id_tienda, p_items)
--    p_items: [{"id_producto": 1, "cantidad": 3}, ...]
--    Devuelve la fila de la venta creada (con su numero_ticket).
--    security invoker: corre con los permisos de quien la llama, asi respeta
--    las politicas RLS de 02_policies.sql (AD-09).
create or replace function public.registrar_venta(p_id_tienda bigint, p_items jsonb)
returns public.venta
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_usuario uuid := auth.uid();
  v_item    record;
  v_stock   numeric;
  v_precio  numeric;
  v_nombre  text;
  v_total   numeric := 0;
  v_ids     bigint[]  := '{}';
  v_cants   numeric[] := '{}';
  v_precios numeric[] := '{}';
  v_venta   public.venta;
begin
  -- a. Quien vende es el usuario con sesion (AD-03)
  if v_usuario is null then
    raise exception 'Debes iniciar sesión para registrar una venta';
  end if;

  -- b. La venta tiene al menos un producto y cada cantidad es mayor que 0 (F-02, reglas)
  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'La venta no tiene productos';
  end if;

  if exists (
    select 1
    from jsonb_to_recordset(p_items) as x (id_producto bigint, cantidad numeric)
    where x.id_producto is null or x.cantidad is null or x.cantidad <= 0
  ) then
    raise exception 'Las cantidades de la venta deben ser mayores que 0';
  end if;

  -- c. Validar todo antes de guardar nada. Cada fila de inventario se bloquea
  --    (for update) hasta el final de la transaccion: si dos cajas venden el
  --    ultimo producto a la vez, la segunda espera, ve el stock nuevo y falla.
  --    Un producto repetido en p_items se suma en una sola linea, y las filas
  --    se bloquean en orden de id para que dos ventas no se bloqueen entre si.
  for v_item in
    select x.id_producto, sum(x.cantidad) as cantidad
    from jsonb_to_recordset(p_items) as x (id_producto bigint, cantidad numeric)
    group by x.id_producto
    order by x.id_producto
  loop
    select i.stock_actual, p.precio_base, p.nombre_producto
      into v_stock, v_precio, v_nombre
    from public.inventario i
    join public.producto p on p.id_producto = i.id_producto
    where i.id_tienda = p_id_tienda
      and i.id_producto = v_item.id_producto
      and p.activo
    for update of i;

    if not found then
      raise exception 'Un producto de la venta no está disponible en esta tienda';
    end if;

    if v_stock < v_item.cantidad then
      raise exception 'No hay existencias suficientes para completar la venta'
        using detail = format('%s: hay %s y se pidieron %s', v_nombre, v_stock, v_item.cantidad);
    end if;

    -- Precio de hoy: se guarda en el detalle para que el historial no cambie
    -- si el precio del producto cambia despues (F-09, F-10).
    v_ids     := v_ids || v_item.id_producto;
    v_cants   := v_cants || v_item.cantidad;
    v_precios := v_precios || v_precio;
    v_total   := v_total + round(v_item.cantidad * v_precio, 2);
  end loop;

  -- d. La venta, a nombre del cajero y de la tienda
  insert into public.venta (id_tienda, id_usuario, numero_ticket, total_venta)
  values (p_id_tienda, v_usuario, 'V-' || nextval('public.venta_numero_seq'), v_total)
  returning * into v_venta;

  -- e. Sus detalles
  insert into public.detalle_venta (id_venta, id_producto, cantidad, precio_unitario, subtotal)
  select v_venta.id_venta, d.id_producto, d.cantidad, d.precio, round(d.cantidad * d.precio, 2)
  from unnest(v_ids, v_cants, v_precios) as d (id_producto, cantidad, precio);

  -- f. Descontar las existencias, solo en esta tienda (AD-05, RNF-05)
  update public.inventario i
  set stock_actual         = i.stock_actual - d.cantidad,
      ultima_actualizacion = now()
  from unnest(v_ids, v_cants) as d (id_producto, cantidad)
  where i.id_tienda   = p_id_tienda
    and i.id_producto = d.id_producto;

  return v_venta;
end;
$$;

-- 3. Solo los usuarios con sesion pueden registrar ventas (AD-09)
revoke execute on function public.registrar_venta(bigint, jsonb) from public, anon;
grant execute on function public.registrar_venta(bigint, jsonb) to authenticated;
grant usage on sequence public.venta_numero_seq to authenticated;
