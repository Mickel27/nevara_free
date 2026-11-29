class DetalleVenta {
  final String idProducto;

  /// Se guarda el nombre para que el historial no cambie
  /// si el producto se elimina después (F-09).
  final String nombreProducto;
  final int cantidad;
  final int precioUnitario;

  const DetalleVenta({
    required this.idProducto,
    required this.nombreProducto,
    required this.cantidad,
    required this.precioUnitario,
  });

  /// Crea un detalle a partir de una fila de `detalle_venta` de Supabase.
  /// El nombre llega anidado desde el join `producto(nombre_producto)`.
  /// Si el join no viene, el nombre queda vacío.
  factory DetalleVenta.fromMap(Map<String, dynamic> map) {
    final producto = map['producto'] as Map<String, dynamic>?;
    return DetalleVenta(
      idProducto: map['id_producto'].toString(),
      nombreProducto: producto?['nombre_producto'] as String? ?? '',
      cantidad: (map['cantidad'] as num).toInt(),
      precioUnitario: (map['precio_unitario'] as num).round(),
    );
  }

  int get subtotal => cantidad * precioUnitario;
}
