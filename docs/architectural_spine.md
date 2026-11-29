---
documento: architectural_spine
proyecto: NevaraFresh
version: 0.2.0
fecha: 2026-11-28
basado_en: [prd 0.1.0, requisitos 0.1.0, modelo 0.2.0]
---

# Architectural spine · NevaraFresh

## Resumen

NevaraFresh es una app de inventario y punto de venta para las tiendas de una cadena de supermercados, con dos roles: administrador y cajero. Corre en el navegador de un computador. El backend es Supabase, que da la autenticación, la base de datos y el almacenamiento de las fotos de producto.

## Diagrama

```mermaid
flowchart LR
  admin([Administrador]) --> app[App Flutter web]
  cajero([Cajero]) --> app
  app --> services[Capa de servicios]
  services --> sdk[supabase_flutter]
  sdk --> auth[Auth]
  sdk --> db[(Base de datos · PostgREST)]
  sdk --> storage[Storage · bucket productos]
  db --> rpc[Funciones SQL · registrar_venta, reponer_existencias]
```

## Stack

- Frontend: Flutter 3.x y Dart 3.x. Plataforma: web, en computador.
- SDK: `supabase_flutter`. Selección de imágenes: `image_picker`.
- Backend: Supabase con Auth, base de datos (Postgres + PostgREST) y Storage.
- Scripts de la base de datos: carpeta `supabase/`, numerados en el orden en que se ejecutan en el SQL Editor.

## Qué cubre cada servicio

- **Auth**: registro, inicio y cierre de sesión con correo y contraseña. Al registrarse una cuenta, un trigger crea su fila en la tabla `usuario` con su rol y su tienda. Las cuentas de demostración del administrador y del cajero también son cuentas de Auth.
- **Base de datos**: tiendas, usuarios con su rol y su tienda, categorías, productos, inventario por tienda, ventas con su detalle y reposiciones (detalle en `docs/modelo.md`). Las operaciones que tocan varias tablas a la vez se hacen con funciones SQL llamadas por RPC: `registrar_venta` y `reponer_existencias`.
- **Storage**: bucket público `productos` con las fotos de los productos. La tabla `producto` guarda la ruta de la foto en `foto_path`; la app arma la URL pública a partir de esa ruta.

## Invariantes

### AD-01 · Sin backend propio

- **Regla:** la app habla directo con Supabase.
- **Evita:** que alguien monte un servidor aparte para una sola funcionalidad.

### AD-02 · Una capa de servicios

- **Regla:** solo los servicios de la app (`lib/services/`) llaman a Supabase; las Screens les piden los datos a los servicios.
- **Evita:** consultas repetidas y distintas a la misma tabla regadas por la app.

### AD-03 · El usuario es el de Auth

- **Regla:** el usuario de la base de datos se identifica con el id (`uuid`) de su cuenta de Auth, y ahí se guardan su rol y su tienda.
- **Evita:** dos identidades para la misma persona.

### AD-04 · El rol decide el acceso

- **Regla:** después de iniciar sesión se lee el rol del usuario y la navegación muestra solo los destinos de ese rol. El cajero solo trabaja con datos de su tienda.
- **Evita:** que un cajero entre al resumen de la cadena o al inventario de otra tienda.

### AD-05 · Las existencias viven solo en el inventario

- **Regla:** las existencias de un producto en una tienda están en una sola fila de inventario. Una venta resta y una reposición suma sobre esa fila; el producto no guarda existencias. La reposición se hace con la función `reponer_existencias`, que guarda la reposición y suma al inventario juntas.
- **Evita:** que dos lugares digan cantidades distintas para el mismo producto en la misma tienda.

### AD-06 · Una venta se registra completa

- **Regla:** la venta, sus detalles y el descuento de existencias se guardan juntos en la función `registrar_venta`; si algo falla (por ejemplo, no alcanza el stock), no se guarda nada.
- **Evita:** ventas registradas sin descontar inventario, o inventario descontado sin venta.

### AD-07 · El estado vive en la Screen anfitriona

- **Regla:** cada Screen guarda los datos de su parte de la app, junto con su estado de carga y de error; las Pages y los componentes los reciben y avisan los cambios hacia arriba.
- **Evita:** copias de los mismos datos en distintas partes de la interfaz que se desincronizan.

### AD-08 · Llaves fuera del código

- **Regla:** la URL y la publishable key se leen con `String.fromEnvironment` desde un archivo `env.json` local, que se pasa con `--dart-define-from-file=env.json`. El repositorio solo tiene `env.example.json`; `env.json` está en el `.gitignore`. La secret key nunca va en la app ni en el repositorio.
- **Evita:** cambiar de proyecto editando diez archivos, o exponer las llaves.

### AD-09 · Solo usuarios con sesión

### AD-09 · Solo usuarios con sesión

- **Regla:** todas las tablas tienen RLS activo con políticas `to authenticated`; sin sesión, la API no deja leer ni escribir. Subir fotos al bucket también exige sesión; verlas es público. Única excepción: la tabla `tienda` se puede leer sin sesión, porque el registro de cajero (F-12) muestra la lista de tiendas antes de que la persona tenga cuenta; son nombres y ciudades de las sedes, no datos privados.
- **Evita:** que cualquiera con la publishable key lea o modifique los datos de la cadena.

### AD-10 · Errores traducidos en un solo lugar

- **Regla:** los errores de Supabase (base de datos, Auth, Storage) y de conexión se convierten en mensajes para el usuario en `lib/services/manejo_errores.dart`; las Screens muestran ese mensaje.
- **Evita:** mensajes técnicos en pantalla o cada pantalla manejando los errores a su manera.

## Diferido

- **Seguridad por rol en la base de datos**: las políticas RLS distinguen con sesión y sin sesión, pero no administrador y cajero; el acceso por rol se controla en la app (AD-04).
- **Realtime**: una venta de otra caja se ve al volver a consultar, no al instante.
- **Edge Functions**: no se usan; la lógica de varias tablas va en funciones SQL (AD-05, AD-06).

## Historial

- 0.2.0 · 2026-11-28 · Se integra Storage (fotos de producto) y RLS para usuarios con sesión; registro de usuarios; ventas y reposiciones como funciones SQL; llaves en `env.json`; nuevas invariantes AD-09 y AD-10.
- 0.2.1 · 2026-11-28 · AD-09: excepción de lectura de `tienda` sin sesión para el registro de cajero.
- 0.1.0 · 2026-11-07 · Primera versión.