# [TASK-004] Catálogo de productos y fotos en Storage

## Metadatos
- ID: TASK-004
- Plan asociado: [PLAN-004](../plans/catalogo-storage-plan.md)
- Specs asociadas: [F-07](../../docs/specs/F-07-agregar-producto.md), [F-08](../../docs/specs/F-08-editar-producto.md), [F-09](../../docs/specs/F-09-eliminar-producto.md), [F-13](../../docs/specs/F-13-foto-de-producto.md)
- Responsable: Luis Miguel Delgado
- Rama: `catalogo-storage` (desde `main` con base y auth mergeados)
- Fecha: 2026-11-28
- Estado general: NOT_STARTED

## Cómo usar esta lista
1. Hacer las tareas en orden.
2. Una tarea se marca `- [x]` solo cuando pasa su verificación, en el mismo commit de su código.
3. Un commit por tarea, con el mensaje sugerido.

## Resumen de Progreso
- [x] Tarea 1: Bucket de fotos
- [x] Tarea 2: Modelos del catálogo
- [x] Tarea 3: FotoService
- [ ] Tarea 4: CatalogoService con Supabase
- [ ] Tarea 5: Foto en el formulario de producto
- [ ] Tarea 6: Foto en la tarjeta de producto
- [ ] Tarea 7: Conectar en AdminScreen

---

## Desglose Detallado

### - [x] Tarea 1: Bucket de fotos
- Archivos: `supabase/05_storage.sql` (crear)
- Acciones:
  - [x] 1. Crear el bucket público `productos` (`insert into storage.buckets ... on conflict do nothing`).
  - [x] 2. Políticas de `storage.objects`: subir y actualizar `to authenticated` en ese bucket.
- Verificación:
  - [x] El bucket aparece en Storage y una imagen subida a mano se ve por su URL pública.
- Commit: `feat(sql): crea el bucket de fotos de producto y sus politicas`

### - [x] Tarea 2: Modelos del catálogo
- Archivos: `lib/models/producto.dart`, `categoria.dart`, `tienda.dart`, `test/models/producto_test.dart` (crear)
- Acciones:
  - [x] 1. `Producto`: campo `fotoPath`, `fromMap`, `toMap` y `copyWith`.
  - [x] 2. `Categoria` y `Tienda`: `fromMap`.
  - [x] 3. Pruebas de `Producto` con y sin foto.
- Verificación:
  - [x] `flutter test test/models/producto_test.dart` en verde.
- Commit: `feat(models): agrega fromMap y foto a los modelos del catalogo`

### - [x] Tarea 3: FotoService
- Archivos: `lib/services/foto_service.dart` (crear)
- Acciones:
  - [x] 1. `subir(XFile)` con `uploadBinary` y nombre `<milisegundos>_<nombre>`.
  - [x] 2. `urlPublica(String ruta)` con `getPublicUrl`.
- Verificación:
  - [x] `flutter analyze` sin problemas.
- Commit: `feat(services): agrega FotoService para subir fotos a Storage`

### - [ ] Tarea 4: CatalogoService con Supabase
- Archivos: `lib/services/catalogo_service.dart`, `test/services/catalogo_service_test.dart` (borrar)
- Acciones:
  - [ ] 1. `tiendas`, `categorias`, `productos` (solo activos).
  - [ ] 2. `agregar` (foto opcional + inventario en 0 por tienda), `editar` (foto opcional), `eliminar` (`activo = false`).
  - [ ] 3. `sku` repetido → "Ya existe un producto con ese código"; demás errores con `mensajeDeError`.
- Verificación:
  - [ ] F-07 CA-1 a CA-6 y F-09 contra Supabase.
- Commit: `feat(services): conecta CatalogoService con Supabase`

### - [ ] Tarea 5: Foto en el formulario de producto
- Archivos: `lib/widgets/producto_form.dart`
- Acciones:
  - [ ] 1. "Elegir foto" con `ImagePicker().pickImage(source: ImageSource.gallery)`, vista previa y "Quitar foto".
  - [ ] 2. Devolver el `XFile` junto con el producto.
- Verificación:
  - [ ] F-13 A1 a A3 manual.
- Commit: `feat(widgets): permite elegir la foto en el formulario de producto`

### - [ ] Tarea 6: Foto en la tarjeta de producto
- Archivos: `lib/widgets/tarjeta_producto.dart`, `test/widgets/tarjeta_producto_test.dart`
- Acciones:
  - [ ] 1. Parámetro `String? urlFoto`; `Image.network` con `errorBuilder` que muestra el ícono.
  - [ ] 2. Prueba: sin foto muestra el ícono (F-13 CA-2).
- Verificación:
  - [ ] `flutter test test/widgets` en verde.
- Commit: `feat(widgets): muestra la foto del producto en la tarjeta`

### - [ ] Tarea 7: Conectar en AdminScreen
- Archivos: `lib/screens/admin_screen.dart`, `lib/screens/cajero_screen.dart`, `lib/pages/punto_venta_page.dart`
- Acciones:
  - [ ] 1. `onAgregar`, `onEditar` y `onEliminar` pasan la foto y muestran cargando y error.
  - [ ] 2. El punto de venta pasa `urlFoto` a cada `TarjetaProducto`.
- Verificación:
  - [ ] F-07, F-08, F-09 y F-13 completas contra Supabase, incluyendo cerrar y abrir la app.
- Commit: `feat(screens): conecta el catalogo y las fotos en las pantallas`