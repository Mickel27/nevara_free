# NevaraFresh

App de inventario y punto de venta para las tiendas de la cadena de supermercados NevaraFresh. Tiene dos roles:

- **Cajero**: registra las ventas de su tienda y consulta las existencias y sus ventas.
- **Administrador**: ve el resumen de la cadena, gestiona el inventario por tienda, repone existencias, mantiene el catálogo de productos (con foto) y revisa el historial de ventas.

Frontend en **Flutter web** y backend en **Supabase** (Auth, base de datos PostgreSQL y Storage). Proyecto del curso Seminario de Ingeniería de Software, Universidad Icesi, 2026-2.

## Requisitos

- [Flutter](https://docs.flutter.dev/get-started/install) 3.x (Dart 3.x).
- Google Chrome.
- Una cuenta en [Supabase](https://supabase.com).
- En Windows: **Modo de desarrollador** activado (Flutter lo pide para los plugins). Se activa con `start ms-settings:developers`.
- No guardar el proyecto dentro de OneDrive: bloquea las carpetas que Flutter genera al compilar.

## 1. Configurar Supabase

1. Crear un proyecto nuevo en Supabase.
2. En **Authentication → Sign In / Providers → Email**, desactivar **Confirm email** (el registro de cajero entra directo, sin enlace de confirmación).
3. En **Authentication → Users → Add user → Create new user**, crear las cuentas de demostración con **Auto Confirm User** marcado y contraseña `nevara123`:
   - `laura.gomez@nevarafresh.com` (administradora)
   - `carlos.ruiz@nevarafresh.com` (cajero de Sede Norte)
4. En el **SQL Editor**, ejecutar los scripts de la carpeta `supabase/` **en este orden**:

| Script | Qué hace |
| :--- | :--- |
| `01_schema.sql` | Crea las 8 tablas del modelo de datos (`docs/modelo.md`) |
| `02_policies.sql` | Activa RLS: solo usuarios con sesión leen y escriben |
| `03_seed.sql` | Tiendas, categorías, productos e inventario iniciales |
| `04_auth.sql` | Trigger que crea el usuario al registrarse, filas de las cuentas demo y lectura de tiendas para el registro |
| `05_storage.sql` | Bucket público `productos` para las fotos y sus políticas |
| `06_reposicion.sql` | Función `reponer_existencias` (reposición en una transacción) |
| `07_ventas.sql` | Función `registrar_venta` (venta, detalles y descuento de stock en una transacción) |
| `08_resumen.sql` | Vistas del resumen de la cadena (`ventas_por_dia`, `productos_bajo_stock`) |

Todos los scripts se pueden ejecutar varias veces sin duplicar datos.

## 2. Variables de entorno

La app lee la conexión a Supabase de un archivo `env.json` que **no se sube al repositorio** (está en `.gitignore`).

1. Copiar `env.example.json` como `env.json` en la raíz del proyecto.
2. Reemplazar los valores con los del proyecto de Supabase (**Project Settings → API Keys** y el botón **Connect**):

```json
{
  "SUPABASE_URL": "https://<id-del-proyecto>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
}
```

| Variable | Dónde se obtiene |
| :--- | :--- |
| `SUPABASE_URL` | URL del proyecto (`https://<id-del-proyecto>.supabase.co`) |
| `SUPABASE_PUBLISHABLE_KEY` | Publishable key del proyecto |

La **secret key** de Supabase nunca se usa en la app ni se sube al repositorio.

## 3. Instalar y ejecutar

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=env.json
```

`--dart-define-from-file=env.json` le pasa a la app las variables de entorno; sin él, la app no se puede conectar a Supabase.

## Cuentas de prueba

| Rol | Correo | Contraseña |
| :--- | :--- | :--- |
| Administrador | `laura.gomez@nevarafresh.com` | `nevara123` |
| Cajero (Sede Norte) | `carlos.ruiz@nevarafresh.com` | `nevara123` |

También se entra con los botones **Demo administrador** y **Demo cajero** del inicio de sesión, o se crea una cuenta de cajero nueva con **Crear cuenta**.

## Pruebas

```bash
flutter analyze
flutter test
```

## Estructura

```
lib/
├── main.dart        Inicializa Supabase y la app
├── auth_gate.dart   Decide la pantalla según la sesión y el rol
├── routes/          Rutas con nombre
├── models/          Clases de datos con fromMap/toMap
├── services/        Única capa que habla con Supabase (Auth, Postgres y Storage)
├── screens/         Pantallas completas: Scaffold y estado
├── pages/           Contenido de cada pantalla, sin Scaffold
├── widgets/         Componentes reutilizables de la galería del Figma
├── theme/           Colores, tipografía y tema de la app
└── utils/           Utilidades de formato
supabase/            Scripts SQL, en orden de ejecución
docs/                Especificación del proyecto (SDD)
.agents/             Planes, tareas y skills para el desarrollo con IA
```

## Documentación y proceso SDD

El desarrollo sigue Spec-Driven Development: cada funcionalidad pasa de una spec a un plan técnico y de ahí a tareas pequeñas y verificables, que se usan como insumo para las herramientas de IA.

- `docs/prd.md`: problema, usuarios, objetivos y alcance.
- `docs/requisitos.md`: requisitos funcionales y no funcionales.
- `docs/modelo.md`, `docs/MER_V2.pdf` y `docs/MR_V2.pdf`: modelo de datos y su traducción a PostgreSQL.
- `docs/architectural_spine.md`: arquitectura e invariantes.
- `docs/specs/`: specs funcionales F-01 a F-13 y su índice.
- `.agents/plans/`: planes técnicos de cada parte de la entrega.
- `.agents/tasks/`: tareas de cada plan, marcadas a medida que se implementan.
- `docs/figma/`: diseño de las pantallas y galería de componentes.

## Equipo

- Jeanfer Stiven Rivera
- Santiago Samboni
- Luis Miguel Delgado
- Miguel Ángel Blanco
- Santiago Sierra