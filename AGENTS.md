# NevaraFresh · Guía para agentes

Punto de entrada para los agentes de IA que trabajan en este repositorio. Léelo antes de cambiar código o documentos.

## Qué es la app

App de inventario y punto de venta para las tiendas de la cadena de supermercados NevaraFresh. Tiene dos roles:

- **Cajero**: registra las ventas de su tienda y consulta las existencias y sus ventas.
- **Administrador**: ve el resumen de la cadena, gestiona el inventario por tienda, repone existencias, mantiene el catálogo de productos y revisa el historial de ventas.

Corre en el navegador de un computador. Frontend en Flutter web y backend en Supabase (Auth, base de datos PostgreSQL y Storage).

## Estructura del proyecto

```
lib/
├── main.dart        Punto de entrada, inicializa Supabase y MaterialApp
├── auth_gate.dart   Decide la pantalla según la sesión y el rol
├── routes/          Nombres de ruta y mapa de rutas
├── models/          Clases de datos con fromMap/toMap (Producto, Inventario, Venta...)
├── services/        Única capa que habla con Supabase (Auth, Postgres y Storage)
├── screens/         Pantallas completas: Scaffold, menú lateral y estado
├── pages/           Contenido de cada pantalla, sin Scaffold
├── widgets/         Componentes reutilizables de la galería del Figma
├── theme/           Colores, tipografía y tema de la app
└── utils/           Utilidades de formato
supabase/            Scripts SQL (01_schema.sql a 08_resumen.sql): esquema, RLS, seed, Auth, Storage (bucket `productos`), RPCs y vistas
```

## Reglas de código

- Una Screen provee el Scaffold y guarda el estado de su parte de la app; una Page nunca lleva Scaffold propio.
- Las Pages y los widgets reciben datos por constructor y avisan los cambios con callbacks. Ninguna Page guarda por su cuenta los datos de la app.
- Cada componente de la galería del Figma se construye una sola vez en `widgets/` y se reutiliza.
- Solo `services/` llama a Supabase (ver `docs/architectural_spine.md`).
- No se escribe código sin una spec en `docs/specs/` que lo respalde.

## Documentos

La carpeta `docs/` tiene la especificación del proyecto, en este orden:

- `docs/prd.md`: el problema, los usuarios, los objetivos y el alcance.
- `docs/requisitos.md`: requisitos funcionales y no funcionales, ligados a los objetivos.
- `docs/modelo.md`: el modelo de datos del equipo.
- `docs/architectural_spine.md`: stack, servicios e invariantes de arquitectura.
- `docs/specs/`: una spec funcional por funcionalidad, el índice (`README.md`) y el reporte de calidad (`reporte.md`).
- `docs/figma/`: las pantallas y la galería de componentes del diseño.

## Skills

En `.agents/skills/` están las skills del curso para generar y revisar los documentos: `sdd-prd`, `sdd-requisitos`, `sdd-arquitectura`, `sdd-specs` y `sdd-critica`.
