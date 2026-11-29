import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/resumen.dart';
import 'manejo_errores.dart';

/// Resumen de la cadena (F-04). Lee las vistas de 08_resumen.sql:
/// los totales los calcula la base de datos, no la app.
class ResumenService {
  ResumenService._();

  static final ResumenService instancia = ResumenService._();

  SupabaseClient get _db => Supabase.instance.client;

  /// Carga el resumen de toda la cadena, o de una tienda si se pasa [idTienda].
  /// [hoy] solo se usa para probar con una fecha fija.
  Future<Resumen> cargar({String? idTienda, DateTime? hoy}) async {
    final fecha = hoy ?? DateTime.now();
    // 14 días: esta semana y la anterior, para la variación (F-04).
    final desde = DateTime(fecha.year, fecha.month, fecha.day - 13);
    final tienda = idTienda == null ? null : int.tryParse(idTienda) ?? idTienda;

    try {
      // Ventas de los últimos 14 días (vista ventas_por_dia)
      var consultaVentas = _db.from('ventas_por_dia').select().gte('dia', _fecha(desde));
      // Productos en riesgo (vista productos_bajo_stock)
      var consultaBajoStock = _db.from('productos_bajo_stock').select();
      if (tienda != null) {
        consultaVentas = consultaVentas.eq('id_tienda', tienda);
        consultaBajoStock = consultaBajoStock.eq('id_tienda', tienda);
      }

      // Las tres consultas de listas se lanzan al mismo tiempo
      final resultados = await Future.wait([
        consultaVentas,
        consultaBajoStock,
        _db.from('tienda').select('id_tienda, ciudad'),
      ]);
      final filasVentas = resultados[0];
      final filasBajoStock = resultados[1];
      final tiendas = resultados[2];

      // Cantidad de productos activos, sin traer las filas
      final productos = await _db
          .from('producto')
          .select('id_producto')
          .eq('activo', true)
          .count(CountOption.exact);

      return Resumen.desdeFilas(
        productosRegistrados: productos.count,
        numeroTiendas: tiendas.length,
        numeroCiudades: tiendas.map((t) => t['ciudad']).toSet().length,
        filasVentas: filasVentas,
        filasBajoStock: filasBajoStock,
        hoy: fecha,
      );
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// 'AAAA-MM-DD', el formato de la columna `dia` de la vista.
  String _fecha(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}