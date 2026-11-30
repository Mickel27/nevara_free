import 'producto.dart';

/// Un producto dentro de la venta en curso. Solo existe en la
/// interfaz; no se guarda.
class ItemCarrito {
  final Producto producto;
  final int cantidad;

  /// Existencias del producto en la tienda, para no superarlas (F-02).
  final int existenciasDisponibles;

  const ItemCarrito({
    required this.producto,
    required this.cantidad,
    required this.existenciasDisponibles,
  });

  int get subtotal => producto.precio * cantidad;

  bool get puedeSumar => cantidad < existenciasDisponibles;

  /// Item de la venta como lo recibe la función `registrar_venta`
  /// de 07_ventas.sql: `{"id_producto": 1, "cantidad": 3}`.
  Map<String, dynamic> toMap() {
    return {
      'id_producto': int.tryParse(producto.id) ?? producto.id,
      'cantidad': cantidad,
    };
  }

  ItemCarrito copyWith({int? cantidad}) {
    return ItemCarrito(
      producto: producto,
      cantidad: cantidad ?? this.cantidad,
      existenciasDisponibles: existenciasDisponibles,
    );
  }
}
