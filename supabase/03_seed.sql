-- 03_seed.sql
-- Datos iniciales de NevaraFresh, los mismos de lib/data/mock_data.dart.
-- Ejecutar en el SQL Editor despues de 01_schema.sql y 02_policies.sql.
-- No incluye usuarios ni ventas: dependen de las cuentas de Supabase Auth.
-- Se puede ejecutar varias veces sin duplicar datos.

-- 1. Tiendas
insert into public.tienda (nombre_tienda, ciudad)
select v.nombre, v.ciudad
from (values
  ('Sede Norte',    'Cali'),
  ('Sede Sur',      'Bogotá'),
  ('Sede Laureles', 'Medellín'),
  ('Sede Centro',   'Bucaramanga'),
  ('Sede El Prado', 'Barranquilla')
) as v (nombre, ciudad)
where not exists (
  select 1 from public.tienda t where t.nombre_tienda = v.nombre
);

-- 2. Categorias
insert into public.categoria (nombre_categoria) values
  ('Lácteos'),
  ('Granos'),
  ('Huevos'),
  ('Panadería'),
  ('Frutas'),
  ('Verduras'),
  ('Bebidas')
on conflict (nombre_categoria) do nothing;

-- 3. Productos (la categoria se busca por su nombre)
insert into public.producto
  (id_categoria, sku, nombre_producto, precio_base, unidad_medida, es_perecedero)
select c.id_categoria, v.sku, v.nombre, v.precio, v.unidad, v.perecedero
from (values
  ('P001', 'Leche entera 1L',       'Lácteos',    4200, 'und.', true),
  ('P002', 'Arroz blanco 1 kg',     'Granos',     5800, 'und.', false),
  ('P003', 'Huevos AA ×30',         'Huevos',    18900, 'und.', true),
  ('P004', 'Pan tajado 500 g',      'Panadería',  6500, 'und.', true),
  ('P005', 'Banano ×kg',            'Frutas',     3200, 'kg',   true),
  ('P006', 'Tomate chonto ×kg',     'Verduras',   4800, 'kg',   true),
  ('P007', 'Gaseosa 1,5 L',         'Bebidas',    5500, 'und.', false),
  ('P008', 'Queso campesino 500 g', 'Lácteos',   12900, 'und.', true),
  ('P009', 'Manzana roja ×kg',      'Frutas',     7900, 'kg',   true),
  ('P010', 'Agua 600 ml',           'Bebidas',    1800, 'und.', false)
) as v (sku, nombre, categoria, precio, unidad, perecedero)
join public.categoria c on c.nombre_categoria = v.categoria
on conflict (sku) do nothing;

-- 4. Inventario: existencias y minimo de cada producto en cada tienda.
-- Sede Norte usa los valores del Figma: Huevos, Tomate y Agua en bajo stock; Pan agotado.
insert into public.inventario (id_tienda, id_producto, stock_actual, stock_minimo)
select t.id_tienda, p.id_producto, v.stock, v.minimo
from (values
  ('Sede Norte',    'P001', 30, 10),
  ('Sede Norte',    'P002', 54, 15),
  ('Sede Norte',    'P003',  8, 10),
  ('Sede Norte',    'P004',  0, 12),
  ('Sede Norte',    'P005', 42, 12),
  ('Sede Norte',    'P006',  6, 10),
  ('Sede Norte',    'P007', 60, 20),
  ('Sede Norte',    'P008', 15,  8),
  ('Sede Norte',    'P009', 22, 10),
  ('Sede Norte',    'P010',  9, 15),
  ('Sede Sur',      'P001',  7, 10),
  ('Sede Sur',      'P002', 40, 15),
  ('Sede Sur',      'P003', 25, 10),
  ('Sede Sur',      'P004', 18, 12),
  ('Sede Sur',      'P005', 35, 12),
  ('Sede Sur',      'P006', 20, 10),
  ('Sede Sur',      'P007', 48, 20),
  ('Sede Sur',      'P008', 12,  8),
  ('Sede Sur',      'P009', 30, 10),
  ('Sede Sur',      'P010', 40, 15),
  ('Sede Laureles', 'P001', 28, 10),
  ('Sede Laureles', 'P002', 36, 15),
  ('Sede Laureles', 'P003', 20, 10),
  ('Sede Laureles', 'P004', 15, 12),
  ('Sede Laureles', 'P005', 30, 12),
  ('Sede Laureles', 'P006', 18, 10),
  ('Sede Laureles', 'P007', 55, 20),
  ('Sede Laureles', 'P008', 14,  8),
  ('Sede Laureles', 'P009', 26, 10),
  ('Sede Laureles', 'P010', 50, 15),
  ('Sede Centro',   'P001', 33, 10),
  ('Sede Centro',   'P002', 45, 15),
  ('Sede Centro',   'P003', 22, 10),
  ('Sede Centro',   'P004', 20, 12),
  ('Sede Centro',   'P005', 38, 12),
  ('Sede Centro',   'P006', 25, 10),
  ('Sede Centro',   'P007', 44, 20),
  ('Sede Centro',   'P008', 10,  8),
  ('Sede Centro',   'P009', 24, 10),
  ('Sede Centro',   'P010', 35, 15),
  ('Sede El Prado', 'P001', 26, 10),
  ('Sede El Prado', 'P002', 38, 15),
  ('Sede El Prado', 'P003', 18, 10),
  ('Sede El Prado', 'P004', 16, 12),
  ('Sede El Prado', 'P005', 40, 12),
  ('Sede El Prado', 'P006', 22, 10),
  ('Sede El Prado', 'P007', 52, 20),
  ('Sede El Prado', 'P008', 11,  8),
  ('Sede El Prado', 'P009', 28, 10),
  ('Sede El Prado', 'P010', 45, 15)
) as v (tienda, sku, stock, minimo)
join public.tienda   t on t.nombre_tienda = v.tienda
join public.producto p on p.sku = v.sku
on conflict (id_tienda, id_producto) do nothing;