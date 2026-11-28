-- 02_policies.sql
-- Row Level Security (AD-09). Ejecutar en el SQL Editor despues de 01_schema.sql.
-- Con RLS activo y sin politicas, la API no deja leer ni escribir.
-- Solo los usuarios con sesion (rol "authenticated") tienen politicas;
-- el rol "anon" (sin sesion) no puede hacer nada.
-- El control por rol (administrador / cajero) se hace en la app (AD-04).
-- Se puede ejecutar varias veces.

-- 1. Activar RLS en todas las tablas
alter table public.tienda        enable row level security;
alter table public.categoria     enable row level security;
alter table public.usuario       enable row level security;
alter table public.producto      enable row level security;
alter table public.inventario    enable row level security;
alter table public.venta         enable row level security;
alter table public.detalle_venta enable row level security;
alter table public.reposicion    enable row level security;

-- 2. Quitar las politicas por si el script ya se habia ejecutado
drop policy if exists "autenticados: leer tiendas"        on public.tienda;
drop policy if exists "autenticados: leer categorias"     on public.categoria;
drop policy if exists "autenticados: leer usuarios"       on public.usuario;
drop policy if exists "autenticados: leer productos"      on public.producto;
drop policy if exists "autenticados: crear productos"     on public.producto;
drop policy if exists "autenticados: editar productos"    on public.producto;
drop policy if exists "autenticados: leer inventario"     on public.inventario;
drop policy if exists "autenticados: crear inventario"    on public.inventario;
drop policy if exists "autenticados: editar inventario"   on public.inventario;
drop policy if exists "autenticados: leer ventas"         on public.venta;
drop policy if exists "autenticados: crear ventas"        on public.venta;
drop policy if exists "autenticados: leer detalles"       on public.detalle_venta;
drop policy if exists "autenticados: crear detalles"      on public.detalle_venta;
drop policy if exists "autenticados: leer reposiciones"   on public.reposicion;
drop policy if exists "autenticados: crear reposiciones"  on public.reposicion;

-- 3. Catalogos de solo lectura para la app
create policy "autenticados: leer tiendas"
  on public.tienda for select to authenticated using (true);

create policy "autenticados: leer categorias"
  on public.categoria for select to authenticated using (true);

-- Usuarios: se leen para el rol, la tienda y el nombre del cajero.
-- La fila la crea el trigger de 04_auth.sql, no la app.
create policy "autenticados: leer usuarios"
  on public.usuario for select to authenticated using (true);

-- 4. Productos: listar, agregar y editar (eliminar = poner activo en falso, es un update)
create policy "autenticados: leer productos"
  on public.producto for select to authenticated using (true);
create policy "autenticados: crear productos"
  on public.producto for insert to authenticated with check (true);
create policy "autenticados: editar productos"
  on public.producto for update to authenticated using (true) with check (true);

-- 5. Inventario: listar, crear filas (producto nuevo) y actualizar (minimo, ventas, reposiciones)
create policy "autenticados: leer inventario"
  on public.inventario for select to authenticated using (true);
create policy "autenticados: crear inventario"
  on public.inventario for insert to authenticated with check (true);
create policy "autenticados: editar inventario"
  on public.inventario for update to authenticated using (true) with check (true);

-- 6. Ventas y sus detalles: listar y crear (no se editan ni se borran)
create policy "autenticados: leer ventas"
  on public.venta for select to authenticated using (true);
create policy "autenticados: crear ventas"
  on public.venta for insert to authenticated with check (true);

create policy "autenticados: leer detalles"
  on public.detalle_venta for select to authenticated using (true);
create policy "autenticados: crear detalles"
  on public.detalle_venta for insert to authenticated with check (true);

-- 7. Reposiciones: listar y crear
create policy "autenticados: leer reposiciones"
  on public.reposicion for select to authenticated using (true);
create policy "autenticados: crear reposiciones"
  on public.reposicion for insert to authenticated with check (true);