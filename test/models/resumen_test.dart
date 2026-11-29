import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/inventario.dart';
import 'package:proyectof_nevarafresh/models/resumen.dart';

void main() {
  final hoy = DateTime(2026, 11, 28);

  // Filas como las devuelve la vista productos_bajo_stock (valores del Figma).
  final bajoStockSedeNorte = [
    {'id_tienda': 1, 'nombre_tienda': 'Sede Norte', 'nombre_producto': 'Huevos AA ×30', 'stock_actual': 8, 'stock_minimo': 10, 'estado': 'bajo'},
    {'id_tienda': 1, 'nombre_tienda': 'Sede Norte', 'nombre_producto': 'Pan tajado 500 g', 'stock_actual': 0, 'stock_minimo': 12, 'estado': 'agotado'},
    {'id_tienda': 1, 'nombre_tienda': 'Sede Norte', 'nombre_producto': 'Tomate chonto ×kg', 'stock_actual': 6, 'stock_minimo': 10, 'estado': 'bajo'},
    {'id_tienda': 1, 'nombre_tienda': 'Sede Norte', 'nombre_producto': 'Agua 600 ml', 'stock_actual': 9, 'stock_minimo': 15, 'estado': 'bajo'},
    {'id_tienda': 2, 'nombre_tienda': 'Sede Sur', 'nombre_producto': 'Leche entera 1L', 'stock_actual': 7, 'stock_minimo': 10, 'estado': 'bajo'},
  ];

  group('Resumen.desdeFilas', () {
    test('suma las ventas del mismo día de varias tiendas', () {
      final resumen = Resumen.desdeFilas(
        productosRegistrados: 10,
        numeroTiendas: 5,
        numeroCiudades: 5,
        filasVentas: [
          {'id_tienda': 1, 'dia': '2026-11-28', 'cantidad_ventas': 2, 'total': 20000},
          {'id_tienda': 2, 'dia': '2026-11-28', 'cantidad_ventas': 1, 'total': 7400},
          {'id_tienda': 1, 'dia': '2026-11-27', 'cantidad_ventas': 1, 'total': 5000},
        ],
        filasBajoStock: [],
        hoy: hoy,
      );

      expect(resumen.ventasDelDia, 27400);
      expect(resumen.transaccionesDelDia, 3);
      expect(resumen.semana[5].total, 5000); // ayer
    });

    test('la semana siempre tiene 7 días y pone 0 en los días sin ventas', () {
      final resumen = Resumen.desdeFilas(
        productosRegistrados: 10,
        numeroTiendas: 5,
        numeroCiudades: 5,
        filasVentas: [],
        filasBajoStock: [],
        hoy: hoy,
      );

      expect(resumen.semana.length, 7);
      expect(resumen.semana.first.dia, DateTime(2026, 11, 22));
      expect(resumen.semana.last.dia, hoy);
      expect(resumen.semana.every((v) => v.total == 0), isTrue);
    });

    test('ordena el bajo stock de menos a más existencias', () {
      final resumen = Resumen.desdeFilas(
        productosRegistrados: 10,
        numeroTiendas: 5,
        numeroCiudades: 5,
        filasVentas: [],
        filasBajoStock: bajoStockSedeNorte,
        hoy: hoy,
      );

      expect(resumen.productosBajoStock, 5);
      expect(resumen.bajoStock.first.producto, 'Pan tajado 500 g');
      expect(resumen.bajoStock.first.estado, EstadoStock.agotado);
    });

    test('aviso de la tienda con más productos en riesgo (F-04 CA-1)', () {
      final resumen = Resumen.desdeFilas(
        productosRegistrados: 10,
        numeroTiendas: 5,
        numeroCiudades: 5,
        filasVentas: [],
        filasBajoStock: bajoStockSedeNorte,
        hoy: hoy,
      );

      expect(
        resumen.mensajeAlerta,
        'Sede Norte: 3 productos en bajo stock y 1 agotado. Revisa el inventario.',
      );
      expect(resumen.detalleBajoStock, '4 en Sede Norte');
    });

    test('sin productos en riesgo no hay aviso (F-04 CA-5)', () {
      final resumen = Resumen.desdeFilas(
        productosRegistrados: 10,
        numeroTiendas: 5,
        numeroCiudades: 5,
        filasVentas: [],
        filasBajoStock: [],
        hoy: hoy,
      );

      expect(resumen.mensajeAlerta, isNull);
      expect(resumen.detalleBajoStock, 'Todo en orden');
    });
  });

  group('Variación frente a la semana anterior', () {
    Resumen conVentas(List<Map<String, dynamic>> filas) => Resumen.desdeFilas(
          productosRegistrados: 10,
          numeroTiendas: 5,
          numeroCiudades: 5,
          filasVentas: filas,
          filasBajoStock: [],
          hoy: hoy,
        );

    test('compara esta semana con los 7 días anteriores', () {
      final resumen = conVentas([
        {'id_tienda': 1, 'dia': '2026-11-28', 'cantidad_ventas': 3, 'total': 54200}, // hoy
        {'id_tienda': 1, 'dia': '2026-11-22', 'cantidad_ventas': 2, 'total': 54200}, // primer día de la semana
        {'id_tienda': 1, 'dia': '2026-11-20', 'cantidad_ventas': 4, 'total': 100000}, // semana anterior
      ]);

      expect(resumen.totalSemana, 108400);
      expect(resumen.totalSemanaAnterior, 100000);
      expect(resumen.variacionSemanal, '+8,4% vs. semana anterior');
    });

    test('muestra la baja con signo menos', () {
      final resumen = conVentas([
        {'id_tienda': 1, 'dia': '2026-11-28', 'cantidad_ventas': 1, 'total': 75000},
        {'id_tienda': 2, 'dia': '2026-11-15', 'cantidad_ventas': 2, 'total': 100000},
      ]);

      expect(resumen.variacionSemanal, '−25,0% vs. semana anterior');
    });

    test('sin ventas la semana anterior no hay variación', () {
      final resumen = conVentas([
        {'id_tienda': 1, 'dia': '2026-11-28', 'cantidad_ventas': 1, 'total': 20000},
      ]);

      expect(resumen.variacionSemanal, isNull);
    });

    test('las ventas de hace más de 14 días no cuentan', () {
      final resumen = conVentas([
        {'id_tienda': 1, 'dia': '2026-11-14', 'cantidad_ventas': 1, 'total': 99000},
      ]);

      expect(resumen.totalSemanaAnterior, 0);
    });
  });
}