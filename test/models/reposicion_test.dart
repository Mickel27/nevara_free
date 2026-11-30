import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/reposicion.dart';

void main() {
  test('fromMap construye Reposicion y pasa fecha UTC a local', () {
    const fechaUtc = '2026-11-28T15:30:00Z';
    final reposicion = Reposicion.fromMap({
      'id_reposicion': 12,
      'id_tienda': 1,
      'id_producto': 3,
      'id_usuario': 'u-admin-1',
      'cantidad_solicitada': 24.0,
      'cantidad_recibida': 24,
      'fecha_solicitud': fechaUtc,
      'fecha_entrega': fechaUtc,
    });

    expect(reposicion.id, '12');
    expect(reposicion.idTienda, '1');
    expect(reposicion.idProducto, '3');
    expect(reposicion.idUsuario, 'u-admin-1');
    expect(reposicion.unidades, 24);
    expect(reposicion.fecha, DateTime.parse(fechaUtc).toLocal());
  });
}
