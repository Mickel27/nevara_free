import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/detalle_venta.dart';
import 'package:proyectof_nevarafresh/models/venta.dart';

void main() {
  // Fila como la devuelve Supabase con
  // select('*, detalle_venta(*, producto(nombre_producto)), usuario(nombre_completo)').
  final filaVenta = <String, dynamic>{
    'id_venta': 7,
    'id_tienda': 1,
    'id_usuario': '0b6f1c2e-1111-4a7b-9c3d-123456789abc',
    'numero_ticket': 'V-1043',
    'fecha_hora': '2026-11-29T15:30:00+00:00',
    'total_venta': 27400,
    'metodo_pago': null,
    'detalle_venta': [
      {
        'id_detalle_venta': 1,
        'id_venta': 7,
        'id_producto': 1,
        'cantidad': 3,
        'precio_unitario': 4200.00,
        'subtotal': 12600.00,
        'producto': {'nombre_producto': 'Leche entera 1L'},
      },
      {
        'id_detalle_venta': 2,
        'id_venta': 7,
        'id_producto': 2,
        'cantidad': 2,
        'precio_unitario': 5800.00,
        'subtotal': 11600.00,
        'producto': {'nombre_producto': 'Arroz blanco 1 kg'},
      },
      {
        'id_detalle_venta': 3,
        'id_venta': 7,
        'id_producto': 5,
        'cantidad': 1,
        'precio_unitario': 3200.00,
        'subtotal': 3200.00,
        'producto': {'nombre_producto': 'Banano ×kg'},
      },
    ],
    'usuario': {'nombre_completo': 'Carlos Ruiz'},
  };

  group('DetalleVenta.fromMap', () {
    test('convierte los números de la base y lee el nombre del producto', () {
      final detalle = DetalleVenta.fromMap(filaVenta['detalle_venta'][0] as Map<String, dynamic>);

      expect(detalle.idProducto, '1');
      expect(detalle.nombreProducto, 'Leche entera 1L');
      expect(detalle.cantidad, 3);
      expect(detalle.precioUnitario, 4200);
      expect(detalle.subtotal, 12600);
    });

    test('sin el join de producto, el nombre queda vacío', () {
      final detalle = DetalleVenta.fromMap({
        'id_producto': 4,
        'cantidad': 1,
        'precio_unitario': 6500,
      });

      expect(detalle.nombreProducto, '');
    });
  });

  group('Venta.fromMap', () {
    test('arma la venta con sus detalles y el nombre del cajero', () {
      final venta = Venta.fromMap(filaVenta);

      expect(venta.id, '7');
      expect(venta.numero, 'V-1043');
      expect(venta.idTienda, '1');
      expect(venta.idUsuario, '0b6f1c2e-1111-4a7b-9c3d-123456789abc');
      expect(venta.nombreCajero, 'Carlos Ruiz');
      expect(venta.detalles.length, 3);
    });

    test('F-02 CA-3: Leche ×3 + Arroz ×2 + Banano ×1 = 6 und. y \$27.400', () {
      final venta = Venta.fromMap(filaVenta);

      expect(venta.unidades, 6);
      expect(venta.total, 27400);
      expect(venta.resumenProductos, 'Leche entera 1L ×3, Arroz blanco 1 kg ×2, Banano ×kg ×1');
    });

    test('la fecha llega en UTC y queda en hora local', () {
      final venta = Venta.fromMap(filaVenta);

      expect(venta.fechaHora.isUtc, isFalse);
      expect(venta.fechaHora.toUtc(), DateTime.utc(2026, 11, 29, 15, 30));
    });

    test('una venta sin detalles ni cajero no falla', () {
      final venta = Venta.fromMap({
        'id_venta': 8,
        'id_tienda': 2,
        'id_usuario': 'abc',
        'numero_ticket': 'V-1044',
        'fecha_hora': '2026-11-29T16:00:00Z',
      });

      expect(venta.detalles, isEmpty);
      expect(venta.total, 0);
      expect(venta.nombreCajero, '');
    });
  });
}
