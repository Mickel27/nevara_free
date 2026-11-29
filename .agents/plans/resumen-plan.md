# [PLAN-007] Resumen de la cadena

## Metadatos
- ID: PLAN-007
- Specs asociadas: [F-04](../../docs/specs/F-04-resumen-de-la-cadena.md)
- Responsable: Jeanfer Rivera
- Rama: `resumen`
- Depende de: PLAN-002 (tablas y datos iniciales). Con PLAN-005 y PLAN-006 las vistas reciben ventas y reposiciones reales, pero el código no cambia
- Fecha: 2026-11-28
- Estado: READY_FOR_TASKS

## Resumen de la Solución
Los indicadores del Dashboard se calculan en la base de datos con dos vistas, en vez de traer todas las ventas y el inventario para calcularlos en Flutter. Un `ResumenService` lee esas vistas y la cantidad de productos. `DashboardPage` sigue sin estado: recibe los datos ya calculados.

## Reutilización Detectada
- Widgets: `TarjetaEstadistica`, `GraficoVentasSemana`, `AlertaBajoStock`, `EtiquetaEstado`, `EstadoVacio`, `EstadoError`.

## Impacto por Capa

### Base de datos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `supabase/08_resumen.sql` | crear | Vista `ventas_por_dia` (tienda, día, cantidad de ventas, total) y vista `productos_bajo_stock` (tienda, producto, stock, mínimo, estado) con `security_invoker = on` para que respeten RLS |

### Modelos
| Archivo | Acción | Descripción |
| :--- | :--- | :--- |
| `lib/models/resumen.dart` | crear | `Resumen`: productos registrados, bajo stock, ventas del día (valor y cantidad), tiendas, ventas por día de la semana, lista de productos en bajo stock y variación frente a la semana anterior |

### Servicios
| Método de `ResumenService` | Descripción |
| :--- | :--- |
| `Future<Resumen> cargar({String? idTienda})` | Lee las dos vistas (filtradas por tienda si se elige; ventas de los últimos 14 días) y cuenta productos activos y tiendas |

### Pages, widgets y Screens
| Archivo | Acción | Responsabilidad |
| :--- | :--- | :--- |
| `lib/pages/dashboard_page.dart` | modificar | Recibe un `Resumen`, `cargando` y `error`; deja de calcular en `build` |
| `lib/widgets/grafico_ventas_semana.dart` | modificar | Recibe los 7 `VentaDelDia` del `Resumen`, la variación y `cargando` |
| `lib/widgets/tarjeta_estadistica.dart` | modificar | Estado de carga (valor "—" mientras carga) |
| `lib/screens/admin_screen.dart` | modificar | Llama a `ResumenService.cargar` al entrar, al cambiar de tienda y después de cada acción; guarda `_resumen`, `_cargandoResumen` y `_errorResumen` |

## Estrategia de Pruebas
| Escenario | Prueba | Archivo |
| :--- | :--- | :--- |
| `Resumen` agrega bien las filas de las vistas | unit test | `test/models/resumen_test.dart` |
| F-04 CA-1 a CA-6 | manual contra Supabase | — |

## Calidad y Riesgos
- Se hace después del merge de inventario y ventas para no chocar en `admin_screen.dart`.