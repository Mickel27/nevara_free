import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/item_carrito.dart';
import 'package:proyectof_nevarafresh/models/producto.dart';

// Productos como llegan de Supabase (ids numéricos como texto), sin mock_data.
const _leche = Producto(id: '1', sku: 'P001', nombre: 'Leche entera 1L', idCategoria: '1', precio: 4200, unidadMedida: 'und.');
const _arroz = Producto(id: '2', sku: 'P002', nombre: 'Arroz blanco 1 kg', idCategoria: '2', precio: 5800, unidadMedida: 'und.');
const _huevos = Producto(id: '3', sku: 'P003', nombre: 'Huevos AA ×30', idCategoria: '3', precio: 18900, unidadMedida: 'und.');
const _banano = Producto(id: '5', sku: 'P005', nombre: 'Banano ×kg', idCategoria: '5', precio: 3200, unidadMedida: 'kg');

void main() {
  test('F-02 CA-3: Leche x3 + Arroz x2 + Banano x1 = 6 und. y \$27.400', () {
    final carrito = [
      const ItemCarrito(producto: _leche, cantidad: 3, existenciasDisponibles: 30),
      const ItemCarrito(producto: _arroz, cantidad: 2, existenciasDisponibles: 54),
      const ItemCarrito(producto: _banano, cantidad: 1, existenciasDisponibles: 42),
    ];
    final unidades = carrito.fold(0, (s, i) => s + i.cantidad);
    final total = carrito.fold(0, (s, i) => s + i.subtotal);
    expect(unidades, 6);
    expect(total, 27400);
  });

  test('F-02 CA-6: no se puede sumar si llegó a las existencias', () {
    const item = ItemCarrito(producto: _huevos, cantidad: 8, existenciasDisponibles: 8);
    expect(item.puedeSumar, isFalse);
  });

  test('toMap: id_producto como número y la cantidad, para registrar_venta', () {
    const item = ItemCarrito(producto: _leche, cantidad: 3, existenciasDisponibles: 30);
    expect(item.toMap(), {'id_producto': 1, 'cantidad': 3});
  });
}
