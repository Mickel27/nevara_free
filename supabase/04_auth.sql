-- 04_auth.sql
-- Autenticacion: cada cuenta de Supabase Auth tiene su fila en public.usuario (AD-03).
-- Ejecutar en el SQL Editor despues de 01, 02 y 03.
-- Se puede ejecutar varias veces.

-- 1. Funcion que crea la fila en usuario cuando se registra una cuenta.
--    Lee el nombre y la tienda de los datos del registro (raw_user_meta_data).
--    El rol siempre es cajero: las cuentas de administrador no se crean desde la app (F-12).
--    Si la cuenta llega sin tienda, no se crea la fila (un cajero sin tienda no es valido).
create or replace function public.crear_usuario_nuevo()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.raw_user_meta_data ->> 'id_tienda' is null then
    return new;
  end if;

  insert into public.usuario (id_usuario, id_tienda, nombre_completo, correo, rol)
  values (
    new.id,
    (new.raw_user_meta_data ->> 'id_tienda')::bigint,
    coalesce(new.raw_user_meta_data ->> 'nombre_completo', new.email),
    new.email,
    'cajero'
  );
  return new;
end;
$$;

-- 2. Trigger: despues de crear cada cuenta en auth.users, ejecuta la funcion
drop trigger if exists al_crear_cuenta on auth.users;
create trigger al_crear_cuenta
  after insert on auth.users
  for each row execute function public.crear_usuario_nuevo();

-- 3. Cuentas de demostracion (botones "Demo administrador" y "Demo cajero").
--    Antes de esta parte, crearlas en Authentication -> Users -> Add user -> Create new user,
--    con "Auto Confirm User" marcado y contrasena nevara123:
--      laura.gomez@nevarafresh.com  (administradora, sin tienda)
--      carlos.ruiz@nevarafresh.com  (cajero de Sede Norte)
--    Si las cuentas aun no existen, estos insert no hacen nada.
insert into public.usuario (id_usuario, id_tienda, nombre_completo, correo, rol)
select u.id, null, 'Laura Gómez', u.email, 'administrador'
from auth.users u
where u.email = 'laura.gomez@nevarafresh.com'
on conflict (id_usuario) do nothing;

insert into public.usuario (id_usuario, id_tienda, nombre_completo, correo, rol)
select u.id, t.id_tienda, 'Carlos Ruiz', u.email, 'cajero'
from auth.users u
join public.tienda t on t.nombre_tienda = 'Sede Norte'
where u.email = 'carlos.ruiz@nevarafresh.com'
on conflict (id_usuario) do nothing;

-- 4. El formulario de registro (F-12) muestra las tiendas antes de tener sesion,
--    asi que el rol anon puede LEER la tabla tienda (nombres y ciudades de las sedes).
--    Las demas tablas siguen cerradas para quien no tiene sesion (AD-09).
drop policy if exists "anonimos: leer tiendas para el registro" on public.tienda;
create policy "anonimos: leer tiendas para el registro"
  on public.tienda for select to anon using (true);