-- 06_reposicion.sql
-- Reposicion de existencias en una sola transaccion (F-06, AD-05).
-- Ejecutar en el SQL Editor despues de 01 a 05.
-- Inserta la reposicion y suma al inventario de la tienda juntas; si algo falla,
-- no se guarda nada.
-- Se puede ejecutar varias veces.

-- reponer_existencias(p_id_tienda, p_id_producto, p_unidades)
--   Devuelve la fila actualizada de `inventario`.
--   security invoker: corre con los permisos de quien la llama, asi respeta
--   las politicas RLS de 02_policies.sql (AD-09).
create or replace function public.reponer_existencias(
  p_id_tienda   bigint,
  p_id_producto bigint,
  p_unidades    numeric
)
returns public.inventario
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_usuario    uuid        := auth.uid();
  v_ahora      timestamptz := now();
  v_inventario public.inventario;
begin
  -- a. Quien repone es el usuario con sesion (AD-03)
  if v_usuario is null then
    raise exception 'Debes iniciar sesión para registrar una reposición';
  end if;

  -- b. Regla F-06: las unidades a reponer deben ser mayores que 0
  if p_unidades is null or p_unidades <= 0 then
    raise exception 'Las unidades a reponer deben ser mayores que 0';
  end if;

  -- c. Bloquear la fila de inventario del producto activo en esa tienda
  select i.*
    into v_inventario
  from public.inventario i
  join public.producto p on p.id_producto = i.id_producto
  where i.id_tienda   = p_id_tienda
    and i.id_producto = p_id_producto
    and p.activo
  for update of i;

  if not found then
    raise exception 'Ese producto no está disponible en esta tienda';
  end if;

  -- d. Registrar la reposicion (un solo paso: solicitud = entrega, F-06)
  insert into public.reposicion (
    id_tienda,
    id_producto,
    id_usuario,
    fecha_solicitud,
    fecha_entrega,
    cantidad_solicitada,
    cantidad_recibida,
    estado
  )
  values (
    p_id_tienda,
    p_id_producto,
    v_usuario,
    v_ahora,
    v_ahora,
    p_unidades,
    p_unidades,
    'recibida'
  );

  -- e. Sumar unidades al stock solo de esa tienda (AD-05, F-06 CA-2)
  update public.inventario
  set stock_actual         = stock_actual + p_unidades,
      ultima_actualizacion = v_ahora
  where id_inventario = v_inventario.id_inventario
  returning * into v_inventario;

  return v_inventario;
end;
$$;

-- Solo los usuarios con sesion pueden registrar reposiciones (AD-09)
revoke execute on function public.reponer_existencias(bigint, bigint, numeric) from public, anon;
grant execute on function public.reponer_existencias(bigint, bigint, numeric) to authenticated;
