-- 01_schema.sql
-- Esquema de NevaraFresh, traducido del MR (docs/MR_Seminario.pdf) a PostgreSQL
-- segun docs/modelo.md v0.2.0. Ejecutar en Supabase: SQL Editor.
-- Orden: 01_schema.sql -> 02_policies.sql -> 03_seed.sql
-- Se puede ejecutar varias veces (create table if not exists).

-- Tiendas de la cadena
create table if not exists public.tienda (
  id_tienda     bigint generated always as identity primary key,
  nombre_tienda varchar(100) not null,
  ciudad        varchar(50)  not null,
  direccion     varchar(150),
  telefono      varchar(20),
  estado        varchar(20)  not null default 'activa'
);

-- Categorias de productos
create table if not exists public.categoria (
  id_categoria     bigint generated always as identity primary key,
  nombre_categoria varchar(80) not null unique,
  descripcion      varchar(255)
);

-- Usuarios: cada fila es una cuenta de Supabase Auth (AD-03)
create table if not exists public.usuario (
  id_usuario      uuid primary key references auth.users (id) on delete cascade,
  id_tienda       bigint references public.tienda (id_tienda),
  nombre_completo varchar(100) not null,
  correo          varchar(100) not null unique,
  rol             varchar(30)  not null check (rol in ('administrador', 'cajero')),
  activo          boolean      not null default true,
  -- El administrador no tiene tienda; el cajero si (modelo.md, ajustes)
  constraint usuario_cajero_con_tienda
    check (rol = 'administrador' or id_tienda is not null)
);

-- Catalogo de productos
create table if not exists public.producto (
  id_producto     bigint generated always as identity primary key,
  id_categoria    bigint        not null references public.categoria (id_categoria),
  sku             varchar(50)   not null unique,
  nombre_producto varchar(120)  not null,
  descripcion     varchar(255),
  precio_base     numeric(10,2) not null check (precio_base >= 0),
  unidad_medida   varchar(20)   not null,
  es_perecedero   boolean       not null default false,
  activo          boolean       not null default true,  -- eliminar = activo false (F-09)
  foto_path       text                                   -- ruta en el bucket productos (F-13)
);

-- Existencias de cada producto en cada tienda (AD-05)
create table if not exists public.inventario (
  id_inventario        bigint generated always as identity primary key,
  id_tienda            bigint        not null references public.tienda (id_tienda),
  id_producto          bigint        not null references public.producto (id_producto),
  stock_actual         numeric(10,2) not null default 0 check (stock_actual >= 0),
  stock_minimo         numeric(10,2) not null default 0 check (stock_minimo >= 0),
  stock_maximo         numeric(10,2),                    -- no se usa en la primera version
  ultima_actualizacion timestamptz   not null default now(),
  constraint uq_tienda_producto unique (id_tienda, id_producto)
);

-- Ventas
create table if not exists public.venta (
  id_venta      bigint generated always as identity primary key,
  id_tienda     bigint        not null references public.tienda (id_tienda),
  id_usuario    uuid          not null references public.usuario (id_usuario),
  numero_ticket varchar(50)   not null unique,
  fecha_hora    timestamptz   not null default now(),
  total_venta   numeric(12,2) not null check (total_venta >= 0),
  metodo_pago   varchar(30)                              -- no se usa en la primera version
);

-- Productos de cada venta
create table if not exists public.detalle_venta (
  id_detalle_venta bigint generated always as identity primary key,
  id_venta         bigint        not null references public.venta (id_venta) on delete cascade,
  id_producto      bigint        not null references public.producto (id_producto),
  cantidad         numeric(10,2) not null check (cantidad > 0),
  precio_unitario  numeric(10,2) not null check (precio_unitario >= 0),
  subtotal         numeric(12,2) not null check (subtotal >= 0),
  descuento        numeric(10,2)                         -- no se usa en la primera version
);

-- Reposiciones (un solo paso: solicitud = entrega)
create table if not exists public.reposicion (
  id_reposicion       bigint generated always as identity primary key,
  id_tienda           bigint        not null references public.tienda (id_tienda),
  id_producto         bigint        not null references public.producto (id_producto),
  id_usuario          uuid          not null references public.usuario (id_usuario),
  fecha_solicitud     timestamptz   not null default now(),
  fecha_entrega       timestamptz,
  cantidad_solicitada numeric(10,2) not null check (cantidad_solicitada > 0),
  cantidad_recibida   numeric(10,2),
  estado              varchar(30)   not null default 'recibida'
);

-- Indices para las consultas mas frecuentes
create index if not exists venta_tienda_fecha_idx  on public.venta (id_tienda, fecha_hora);
create index if not exists venta_usuario_idx       on public.venta (id_usuario);
create index if not exists detalle_venta_venta_idx on public.detalle_venta (id_venta);
create index if not exists inventario_producto_idx on public.inventario (id_producto);