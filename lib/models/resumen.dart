import 'inventario.dart';

/// Un producto con existencias iguales o menores a su mínimo en una tienda.
/// Viene de la vista `productos_bajo_stock` (08_resumen.sql).
class FilaBajoStock {
  final String idTienda;
  final String tienda;
  final String producto;
  final int existencias;
  final int minimo;
  final EstadoStock estado;

  const FilaBajoStock({
    required this.idTienda,
    required this.tienda,
    required this.producto,
    required this.existencias,
    required this.minimo,
    required this.estado,
  });

  factory FilaBajoStock.fromMap(Map<String, dynamic> map) {
    return FilaBajoStock(
      idTienda: map['id_tienda'].toString(),
      tienda: map['nombre_tienda'] as String,
      producto: map['nombre_producto'] as String,
      existencias: (map['stock_actual'] as num).toInt(),
      minimo: (map['stock_minimo'] as num).toInt(),
      estado: map['estado'] == 'agotado' ? EstadoStock.agotado : EstadoStock.bajo,
    );
  }
}

/// Total vendido en un día (para la gráfica de la semana).
class VentaDelDia {
  final DateTime dia;
  final int total;
  final int cantidad;

  const VentaDelDia({required this.dia, required this.total, required this.cantidad});
}

/// Indicadores del resumen de la cadena (F-04), ya calculados a partir
/// de las vistas `ventas_por_dia` y `productos_bajo_stock`.
class Resumen {
  final int productosRegistrados;
  final int numeroTiendas;
  final int numeroCiudades;

  /// Los últimos 7 días, del más antiguo a hoy. Un día sin ventas vale 0.
  final List<VentaDelDia> semana;

  /// Ordenados de menos a más existencias.
  final List<FilaBajoStock> bajoStock;

  /// Total vendido en los 7 días anteriores a [semana], para la variación.
  final int totalSemanaAnterior;

  const Resumen({
    required this.productosRegistrados,
    required this.numeroTiendas,
    required this.numeroCiudades,
    required this.semana,
    required this.bajoStock,
    this.totalSemanaAnterior = 0,
  });

  /// Arma el resumen con las filas de las vistas. [hoy] se recibe
  /// como parámetro para poder probarlo con una fecha fija.
  /// [filasVentas] trae los últimos 14 días: los 7 más recientes son la
  /// semana y los 7 anteriores sirven para la variación.
  factory Resumen.desdeFilas({
    required int productosRegistrados,
    required int numeroTiendas,
    required int numeroCiudades,
    required List<Map<String, dynamic>> filasVentas,
    required List<Map<String, dynamic>> filasBajoStock,
    required DateTime hoy,
  }) {
    // Suma por día (si no se filtra por tienda, hay una fila por tienda y día).
    final totales = <String, int>{};
    final cantidades = <String, int>{};
    for (final fila in filasVentas) {
      final clave = fila['dia'].toString().substring(0, 10);
      totales[clave] = (totales[clave] ?? 0) + (fila['total'] as num).toInt();
      cantidades[clave] = (cantidades[clave] ?? 0) + (fila['cantidad_ventas'] as num).toInt();
    }

    final semana = <VentaDelDia>[];
    for (var d = 6; d >= 0; d--) {
      final dia = DateTime(hoy.year, hoy.month, hoy.day - d);
      final clave = _clave(dia);
      semana.add(VentaDelDia(
        dia: dia,
        total: totales[clave] ?? 0,
        cantidad: cantidades[clave] ?? 0,
      ));
    }

    var totalSemanaAnterior = 0;
    for (var d = 13; d >= 7; d--) {
      totalSemanaAnterior += totales[_clave(DateTime(hoy.year, hoy.month, hoy.day - d))] ?? 0;
    }

    final bajoStock = filasBajoStock.map(FilaBajoStock.fromMap).toList()
      ..sort((a, b) => a.existencias.compareTo(b.existencias));

    return Resumen(
      productosRegistrados: productosRegistrados,
      numeroTiendas: numeroTiendas,
      numeroCiudades: numeroCiudades,
      semana: semana,
      bajoStock: bajoStock,
      totalSemanaAnterior: totalSemanaAnterior,
    );
  }

  /// Fecha como texto 'AAAA-MM-DD', igual que la columna `dia` de la vista.
  static String _clave(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int get ventasDelDia => semana.last.total;
  int get transaccionesDelDia => semana.last.cantidad;
  int get productosBajoStock => bajoStock.length;

  /// Totales de la semana en millones, para la gráfica.
  List<double> get semanaEnMillones => [for (final v in semana) v.total / 1000000];

  int get totalSemana => semana.fold(0, (suma, v) => suma + v.total);

  /// Por ejemplo "+8,4% vs. semana anterior" (F-04, paso 3).
  /// Null si la semana anterior no tuvo ventas: no hay contra qué comparar.
  String? get variacionSemanal {
    if (totalSemanaAnterior == 0) return null;
    final porcentaje = (totalSemana - totalSemanaAnterior) / totalSemanaAnterior * 100;
    final signo = porcentaje >= 0 ? '+' : '−';
    final texto = porcentaje.abs().toStringAsFixed(1).replaceAll('.', ',');
    return '$signo$texto% vs. semana anterior';
  }

  /// Tienda con más productos en riesgo (null si todo está en orden).
  MapEntry<String, List<FilaBajoStock>>? get _tiendaMasAfectada {
    if (bajoStock.isEmpty) return null;
    final porTienda = <String, List<FilaBajoStock>>{};
    for (final fila in bajoStock) {
      porTienda.putIfAbsent(fila.tienda, () => []).add(fila);
    }
    return porTienda.entries.reduce((a, b) => a.value.length >= b.value.length ? a : b);
  }

  /// Texto debajo de "Productos con bajo stock", por ejemplo "4 en Sede Norte".
  String get detalleBajoStock {
    final peor = _tiendaMasAfectada;
    return peor == null ? 'Todo en orden' : '${peor.value.length} en ${peor.key}';
  }

  /// Aviso amarillo del dashboard (F-04 CA-1). Null si no hay productos en riesgo.
  String? get mensajeAlerta {
    final peor = _tiendaMasAfectada;
    if (peor == null) return null;
    final bajos = peor.value.where((f) => f.estado == EstadoStock.bajo).length;
    final agotados = peor.value.where((f) => f.estado == EstadoStock.agotado).length;
    return '${peor.key}: $bajos productos en bajo stock y $agotados agotado${agotados == 1 ? '' : 's'}. Revisa el inventario.';
  }
}