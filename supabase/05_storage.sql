-- 05_storage.sql
-- Bucket publico para las fotos de productos y politicas de acceso en Storage (F-13).
-- Ejecutar en el SQL Editor despues de 01, 02, 03 y 04.
-- Se puede ejecutar varias veces.

-- 1. Bucket publico "productos"
insert into storage.buckets (id, name, public)
values ('productos', 'productos', true)
on conflict (id) do nothing;

-- 2. Politicas sobre storage.objects para el bucket "productos"
--    Lectura publica para mostrar las imagenes mediante su URL publica.
drop policy if exists "Lectura publica de fotos de productos" on storage.objects;
create policy "Lectura publica de fotos de productos"
  on storage.objects for select
  to public
  using (bucket_id = 'productos');

--    Subida y actualizacion restringidas a usuarios autenticados.
drop policy if exists "Subida de fotos de productos para autenticados" on storage.objects;
create policy "Subida de fotos de productos para autenticados"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'productos');

drop policy if exists "Actualizacion de fotos de productos para autenticados" on storage.objects;
create policy "Actualizacion de fotos de productos para autenticados"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'productos')
  with check (bucket_id = 'productos');
