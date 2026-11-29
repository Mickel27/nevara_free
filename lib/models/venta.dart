import 'detalle_venta.dart';

class Venta {
  final String id;

  /// Número visible, por ejemplo "V-1043".
  final String numero;
  final String idTienda;
  final String idUsuario;
  final DateTime fechaHora;
  final List<DetalleVenta> detalles;

  /// Nombre del cajero que registró la venta. Llega con la venta desde
  /// el join `usuario(nombre_completo)`, así el historial no tiene que
  /// buscarlo aparte (F-10).
  final String nombreCajero;

  const Venta({
    required this.id,
    required this.numero,
    required this.idTienda,
    required this.idUsuario,
    required this.fechaHora,
    required this.detalles,
    this.nombreCajero = '',
  });

  /// Crea una Venta a partir de una fila de la tabla `venta` de Supabase,
  /// pedida con `select('*, detalle_venta(*, producto(nombre_producto)), usuario(nombre_completo)')`.
  /// La fecha llega en UTC y se pasa a la hora local del navegador.
  factory Venta.fromMap(Map<String, dynamic> map) {
    final filasDetalle = (map['detalle_venta'] as List?) ?? const [];
    final cajero = map['usuario'] as Map<String, dynamic>?;
    return Venta(
      id: map['id_venta'].toString(),
      numero: map['numero_ticket'] as String,
      idTienda: map['id_tienda'].toString(),
      idUsuario: map['id_usuario'] as String,
      fechaHora: DateTime.parse(map['fecha_hora'] as String).toLocal(),
      detalles: [
        for (final fila in filasDetalle)
          DetalleVenta.fromMap(fila as Map<String, dynamic>),
      ],
      nombreCajero: cajero?['nombre_completo'] as String? ?? '',
    );
  }

  int get total => detalles.fold(0, (suma, d) => suma + d.subtotal);

  int get unidades => detalles.fold(0, (suma, d) => suma + d.cantidad);

  /// Ejemplo: "Leche entera 1L ×3, Pan tajado 500 g ×1".
  String get resumenProductos =>
      detalles.map((d) => '${d.nombreProducto} ×${d.cantidad}').join(', ');
}
