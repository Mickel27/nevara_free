---
id: F-13
titulo: Foto de producto
version: 0.1.0
fecha: 2026-11-28
estado: borrador
autores: [Jeanfer Rivera, Santiago Samboni, Miguel Ángel Blanco, Luis Miguel Delgado, Santiago Sierra]
requisitos: [RF-30, RF-31]
depende_de: [F-07, F-08]
---

# F-13 · Foto de producto

## Objetivo

El administrador le pone una foto a cada producto y el cajero la ve en el catálogo de venta, para reconocer los productos más rápido.

## Historia de usuario

**Como** administrador, **quiero** subir la foto de un producto al agregarlo o editarlo, **para** que los cajeros lo identifiquen de un vistazo en el punto de venta.

## Flujo principal

1. En el formulario de agregar o editar producto, el administrador elige "Elegir foto".
2. El sistema abre el selector de archivos del computador.
3. El administrador elige una imagen y el formulario muestra la vista previa.
4. El administrador guarda el producto.
5. El sistema sube la imagen al bucket `productos` de Supabase Storage, guarda su ruta en `producto.foto_path` y guarda el producto.
6. La foto aparece en la tarjeta del producto en el catálogo de venta.

## Flujos alternos

- **A1 · Producto sin foto:** el administrador guarda sin elegir foto. El producto se guarda con `foto_path` vacío y su tarjeta muestra un ícono en lugar de la foto.
- **A2 · Cambiar la foto:** al editar un producto que ya tiene foto, el administrador elige otra. Al guardar, el producto queda con la foto nueva.
- **A3 · Quitar la foto elegida:** antes de guardar, el administrador elige "Quitar foto" y el formulario vuelve a no tener foto.

## Reglas

- Solo se aceptan imágenes JPG o PNG.
- El nombre del archivo en el bucket incluye la marca de tiempo, para que dos fotos con el mismo nombre no se reemplacen.
- La tabla guarda la ruta del archivo, no la imagen; la app arma la URL pública a partir de la ruta.
- Las fotos se ven sin restricción, pero solo un usuario con sesión puede subirlas.

## Estados

- **Cargando:** mientras se sube la foto y se guarda el producto, "Guardar" muestra que está en proceso y no se puede volver a elegir. Mientras carga la imagen en una tarjeta, se ve un espacio reservado.
- **Vacío:** un producto sin foto muestra un ícono de producto.
- **Error:** si la subida falla, el administrador ve "No se pudo subir la foto. Intenta de nuevo." y el producto no se guarda. Si una imagen no carga en la tarjeta, se muestra el ícono de producto.

## Datos

- Archivo de imagen (bucket `productos`) y su ruta (`producto.foto_path`).

## Criterios de aceptación

```gherkin
Escenario: CA-1
  Dado el formulario de agregar producto con datos válidos y una foto PNG elegida
  Cuando el administrador guarda
  Entonces la foto queda en el bucket "productos", su ruta queda en el producto y la tarjeta del producto la muestra

Escenario: CA-2
  Dado un producto sin foto
  Cuando el cajero abre el catálogo de venta
  Entonces la tarjeta del producto muestra un ícono en lugar de la foto

Escenario: CA-3
  Dado un producto con foto
  Cuando el administrador lo edita, elige otra foto y guarda
  Entonces la tarjeta del producto muestra la foto nueva

Escenario: CA-4
  Dado un producto con foto
  Cuando se cierra la app y se vuelve a abrir
  Entonces el producto sigue mostrando su foto

Escenario: CA-5
  Dada una falla al subir la foto
  Cuando el administrador guarda el producto
  Entonces ve "No se pudo subir la foto. Intenta de nuevo." y el producto no se guarda
```

## Fuera de alcance

- Varias fotos por producto.
- Recortar o editar la imagen dentro de la app.
- Borrar del bucket las fotos que se reemplazan.

## Preguntas abiertas

- Ninguna.

## Historial

- 0.1.0 · 2026-11-28 · Primera versión.