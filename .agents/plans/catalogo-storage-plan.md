# [PLAN-004] Catálogo de productos y fotos en Storage

## Metadatos
- ID: PLAN-004
- Specs asociadas: [F-07](../../docs/specs/F-07-agregar-producto.md), [F-08](../../docs/specs/F-08-editar-producto.md), [F-09](../../docs/specs/F-09-eliminar-producto.md), [F-13](../../docs/specs/F-13-foto-de-producto.md)
- Responsable: Luis Miguel Delgado
- Rama: `catalogo-storage`
- Depende de: PLAN-002, PLAN-003
- Fecha: 2026-11-28
- Estado: READY_FOR_TASKS

## Resumen de la Solución
`CatalogoService` lee y escribe tiendas, categorías y productos en Supabase. Eliminar marca `activo = false`. Las fotos se suben al bucket público `productos` con un `FotoService` igual al `PhotoService` de la clase; la tabla guarda la ruta en `foto_path` y la app arma la URL pública.

## Reutilización Detectada
- Widgets: `ProductoForm`, `TarjetaProducto`, `ModalNF`, `mostrarNotificacion`.
- Modelos: `Producto`, `Categoria`, `Tienda`.

## Impacto por Capa

### Base de datos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `supabase/05_storage.sql` | crear | Bucket público `productos` y políticas de `storage.objects`: insertar y actualizar `to authenticated`, leer público |

### Modelos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `lib/models/producto.dart` | modificar | Campo `String? fotoPath`; `fromMap`, `toMap`; `copyWith` con `fotoPath` |
| `lib/models/categoria.dart`, `tienda.dart` | modificar | `fromMap` |

### Servicios
| Método | Descripción |
| :--- | :--- |
| `CatalogoService.tiendas()`, `categorias()` | `select` ordenado por nombre |
| `CatalogoService.productos()` | `select` de productos con `activo = true`, ordenado por `sku` |
| `CatalogoService.agregar(Producto, {XFile? foto})` | Sube la foto si hay; inserta el producto; inserta una fila de `inventario` en 0 por cada tienda. Si el `sku` existe: "Ya existe un producto con ese código" |
| `CatalogoService.editar(Producto, {XFile? foto})` | Sube la foto nueva si hay y actualiza el producto |
| `CatalogoService.eliminar(String idProducto)` | `update activo = false` |
| `FotoService.subir(XFile)` | `uploadBinary` con nombre `<milisegundos>_<nombre>`; devuelve la ruta |
| `FotoService.urlPublica(String ruta)` | `getPublicUrl` (no usa la red) |

### Widgets y Screens
| Archivo | Acción | Responsabilidad |
| :--- | :--- | :--- |
| `lib/widgets/producto_form.dart` | modificar | Botón "Elegir foto" con `image_picker`, vista previa y "Quitar foto"; devuelve también el `XFile` |
| `lib/widgets/tarjeta_producto.dart` | modificar | Recibe `String? urlFoto`; `Image.network` con `errorBuilder` que muestra el ícono |
| `lib/screens/admin_screen.dart` | modificar | `onAgregar`, `onEditar`, `onEliminar` pasan la foto y muestran cargando y error |
| `lib/screens/cajero_screen.dart`, `punto_venta_page.dart` | modificar | Pasan `urlFoto` a `TarjetaProducto` |

## Diagramas

```mermaid
sequenceDiagram
  actor A as Administrador
  participant F as ProductoForm
  participant S as AdminScreen
  participant C as CatalogoService
  participant FS as FotoService
  participant ST as Storage (productos)
  participant DB as tabla producto
  A->>F: Elegir foto y Guardar
  F->>S: pop(producto, foto)
  S->>C: agregar(producto, foto)
  C->>FS: subir(foto)
  FS->>ST: uploadBinary
  ST-->>C: ruta
  C->>DB: insert (foto_path = ruta)
```

## Estrategia de Pruebas
| Escenario | Prueba | Archivo |
| :--- | :--- | :--- |
| `Producto.fromMap` / `toMap` con y sin foto | unit test | `test/models/producto_test.dart` |
| Tarjeta sin foto muestra ícono (F-13 CA-2) | widget test | `test/widgets/tarjeta_producto_test.dart` |
| F-07, F-08, F-09, F-13 | manual contra Supabase | — |

## Calidad y Riesgos
- Se borra `test/services/catalogo_service_test.dart` (probaba la versión en memoria).
- Las fotos reemplazadas quedan en el bucket (fuera de alcance en F-13).