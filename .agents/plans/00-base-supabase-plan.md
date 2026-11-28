# [PLAN-002] Base de Supabase: configuración, esquema y manejo de errores

## Metadatos
- ID: PLAN-002
- Specs asociadas: todas (F-01 a F-13); modelo: [modelo.md](../../docs/modelo.md); arquitectura: [architectural_spine.md](../../docs/architectural_spine.md)
- Responsable: Jeanfer Rivera
- Rama: `supabase-base`
- Fecha: 2026-11-28
- Estado: READY_FOR_TASKS

## Resumen de la Solución
Se conecta la app a Supabase y se crea la base de datos. La app inicializa el cliente con la URL y la publishable key leídas de `env.json` (AD-08). La base de datos se crea con scripts numerados en `supabase/`, traduciendo el MR a PostgreSQL según `modelo.md`. Se agrega un único traductor de errores (AD-10) que usan todos los servicios. Los servicios siguen lanzando `ServicioException`, así que las Screens no cambian su forma de atrapar errores.

## Decisiones
- Los modelos de Dart conservan `id` como `String`. `fromMap` convierte el `bigint` de la base con `.toString()` y `toMap` lo convierte con `int.parse`. Así las Pages y widgets no cambian.
- Los precios siguen siendo `int` en Dart (pesos sin decimales); en la base son `numeric(10,2)` y `fromMap` usa `(valor as num).toInt()`.
- Los servicios conservan el singleton `instancia` para no tocar las Screens.
- `memoria_datos.dart` y `mock_data.dart` se borran al final (cierre), cuando ningún servicio los use.

## Impacto por Capa

### Configuración
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `pubspec.yaml` | modificar | Agregar `supabase_flutter` e `image_picker` |
| `lib/main.dart` | modificar | `main` async, `WidgetsFlutterBinding.ensureInitialized()` y `Supabase.initialize(url, publishableKey)` con `String.fromEnvironment` |
| `env.example.json` | crear | `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` de ejemplo |
| `.gitignore` | modificar | Ignorar `env.json` |

### Base de datos (`supabase/`)
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `01_schema.sql` | crear | Tablas `tienda`, `usuario`, `categoria`, `producto`, `inventario`, `venta`, `detalle_venta`, `reposicion` con llaves, únicos y checks de `modelo.md`. `usuario.id_usuario uuid references auth.users(id) on delete cascade` |
| `02_policies.sql` | crear | RLS activo en las 8 tablas y políticas `to authenticated` (AD-09) |
| `03_seed.sql` | crear | 5 tiendas, 7 categorías, 10 productos (P001 a P010) e inventario de `mock_data.dart`. Sin usuarios ni ventas (dependen de Auth) |

### Servicios (`lib/services/`)
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `manejo_errores.dart` | crear | `String mensajeDeError(Object error)`: traduce `PostgrestException`, `AuthException`, `StorageException` y errores de red a mensajes en español |
| `servicio_exception.dart` | sin cambios | Se sigue usando para llevar el mensaje a la Screen |

## Diagramas

```mermaid
flowchart LR
  env[env.json] --> main[main.dart · Supabase.initialize]
  main --> app[NevaraFreshApp]
  app --> services[services/*]
  services --> err[manejo_errores.dart]
  services --> sb[(Supabase)]
```

## Estrategia de Pruebas
| Caso | Prueba | Archivo |
| :--- | :--- | :--- |
| Error de base de datos → mensaje | unit test | `test/services/manejo_errores_test.dart` |
| Error de red → "No hay conexión con el servidor" | unit test | `test/services/manejo_errores_test.dart` |
| Esquema y seed | manual en el SQL Editor: correr 01 → 02 → 03 sin errores y contar filas | — |

## Calidad y Riesgos
- `flutter analyze` sin advertencias.
- Riesgo: los archivos `linux/`, `macos/`, `windows/` cambian al agregar plugins; se suben en el mismo commit del `pubspec`.
- Riesgo: sin `env.json`, `Supabase.initialize` falla; el README explica cómo crearlo.