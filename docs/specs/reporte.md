# Reporte de specs · NevaraFresh

Fecha: 2026-11-30 · Revisado: prd 0.2.0 · requisitos 0.2.0 · spine 0.2.1 · modelo 0.2.1 · 13 specs (F-01 y F-02 en v0.3.1; F-03 a F-11 en v0.3.0; F-12 y F-13 en v0.1.0)

## Métricas

- **Completitud** (verde): 33/33 · 100 %
- **Trazabilidad** (verde): RF → objetivo 33/33 · 100 %; spec → RF 13/13 · 100 %
- **Verificabilidad** (verde): 74/74 escenarios Gherkin con Dado / Cuando / Entonces · 100 %; ninguna spec sin criterios
- **Ambigüedad** (amarillo): 1 (F-13 · Objetivo: "rápido")
- **Consistencia** (verde): 0
- **Atomicidad** (verde): 0
- **Pureza funcional** (rojo): 13 (F-01 a F-13 nombran tecnología: Supabase, Supabase Auth, Supabase Storage, bucket `productos`, tablas como `producto`, `inventario`, `venta`, `usuario`, `tienda`, `reposicion`, o funciones SQL como `registrar_venta` y `reponer_existencias`)
- **Preguntas abiertas:** 0
- **Avance de implementación:** todo en borrador en los metadatos (0 aprobadas/implementadas formalmente; 13 de 13 implementadas con Supabase en el código según `docs/specs/README.md`)
- **Estabilidad:** sin cambios mayores (F-01 a F-11 subieron solo versión menor/parche a 0.3.0/0.3.1; F-12 y F-13 en 0.1.0)

## Correcciones propuestas

1. **F-01 a F-13 · Datos, Reglas y Flujo principal (Pureza funcional).** Las 13 specs nombran tablas, columnas, funciones SQL o servicios de Supabase (`Supabase Auth`, `Supabase Storage`, bucket `productos`, `registrar_venta`, `reponer_existencias`, `producto`, `inventario`, etc.). Propuesta: mover esos detalles técnicos a los planes técnicos (`.agents/plans/`) o a `docs/architectural_spine.md` / `docs/modelo.md`, dejando las specs en lenguaje del usuario (por ejemplo, "almacenamiento de fotos" o "catálogo de productos").
2. **F-13 · Objetivo (Ambigüedad) y detalles de formato en F-01 / F-10.** En `F-13-foto-de-producto.md` (Objetivo), reemplazar "más rápido" por un criterio observable (por ejemplo, "para identificar visualmente los productos en el catálogo de venta"). Además, en `F-10-historial-de-ventas.md` (Metadatos) quitar la línea duplicada `version: 0.2.0` y en `F-01-inicio-de-sesion.md` (Fuera de alcance) quitar la línea duplicada "Crear cuentas nuevas.".

## Lo que está bien

- Todos los 33 requisitos funcionales de `docs/requisitos.md` aparecen en el campo `requisitos` de alguna spec (`33/33 · 100 %`) y están trazados a un objetivo `O-01` a `O-08` del PRD.
- Cada una de las 13 specs tiene historia de usuario (Como / quiero / para), estados (Cargando, Vacío, Error) y criterios de aceptación en formato Gherkin con Dado / Cuando / Entonces (`74/74 escenarios`).
- No hay contradicciones funcionales entre las specs, `docs/modelo.md` y `docs/architectural_spine.md` (estados Disponible/Bajo stock/Agotado, conservación del historial al eliminar producto, atomicidad de ventas y reposiciones, y registro exclusivo de cajeros).
- Ninguna spec tiene preguntas abiertas pendientes (`0`).
