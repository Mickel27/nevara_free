class Reposicion {
  final String id;
  final String idTienda;
  final String idProducto;
  final String idUsuario;
  final int unidades;
  final DateTime fecha;

  const Reposicion({
    required this.id,
    required this.idTienda,
    required this.idProducto,
    required this.idUsuario,
    required this.unidades,
    required this.fecha,
  });

  /// Crea una Reposicion a partir de una fila de la tabla `reposicion` de Supabase.
  factory Reposicion.fromMap(Map<String, dynamic> map) {
    final cantidad = (map['cantidad_recibida'] ?? map['cantidad_solicitada']) as num;
    final fechaTexto = (map['fecha_entrega'] ?? map['fecha_solicitud']) as String;
    return Reposicion(
      id: map['id_reposicion'].toString(),
      idTienda: map['id_tienda'].toString(),
      idProducto: map['id_producto'].toString(),
      idUsuario: map['id_usuario'].toString(),
      unidades: cantidad.round(),
      fecha: DateTime.parse(fechaTexto).toLocal(),
    );
  }
}
