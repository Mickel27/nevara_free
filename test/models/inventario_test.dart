import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/inventario.dart';

Inventario _inv(int existencias, int minimo) => Inventario(
      idTienda: 't1',
      idProducto: 'p1',
      existencias: existencias,
      minimo: minimo,
    );

void main() {
  test('0 existencias = Agotado', () {
    expect(_inv(0, 12).estado, EstadoStock.agotado);
  });

  test('F-05 CA-1: 8 existencias con mínimo 10 = Bajo stock', () {
    expect(_inv(8, 10).estado, EstadoStock.bajo);
  });

  test('Existencias iguales al mínimo = Bajo stock', () {
    expect(_inv(10, 10).estado, EstadoStock.bajo);
  });

  test('30 existencias con mínimo 10 = Disponible', () {
    expect(_inv(30, 10).estado, EstadoStock.disponible);
  });

  test('fromMap lee ids y stock numérico de Supabase', () {
    final inv = Inventario.fromMap({
      'id_tienda': 1,
      'id_producto': 3,
      'stock_actual': 8.0,
      'stock_minimo': 10,
    });

    expect(inv.idTienda, '1');
    expect(inv.idProducto, '3');
    expect(inv.existencias, 8);
    expect(inv.minimo, 10);
    expect(inv.estado, EstadoStock.bajo);
  });
}
