import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/usuario.dart';

void main() {
  group('Usuario.fromMap', () {
    test('administrador sin tienda', () {
      final usuario = Usuario.fromMap({
        'id_usuario': '3f2a9c1e-0000-0000-0000-000000000001',
        'id_tienda': null,
        'nombre_completo': 'Laura Gómez',
        'correo': 'laura.gomez@nevarafresh.com',
        'rol': 'administrador',
        'activo': true,
      });

      expect(usuario.id, '3f2a9c1e-0000-0000-0000-000000000001');
      expect(usuario.rol, Rol.administrador);
      expect(usuario.idTienda, isNull);
      expect(usuario.iniciales, 'LG');
    });

    test('cajero con tienda (el id numérico pasa a texto)', () {
      final usuario = Usuario.fromMap({
        'id_usuario': '3f2a9c1e-0000-0000-0000-000000000002',
        'id_tienda': 1,
        'nombre_completo': 'Carlos Ruiz',
        'correo': 'carlos.ruiz@nevarafresh.com',
        'rol': 'cajero',
        'activo': true,
      });

      expect(usuario.rol, Rol.cajero);
      expect(usuario.idTienda, '1');
      expect(usuario.rolTexto, 'Cajero');
    });

    test('usuario inactivo', () {
      final usuario = Usuario.fromMap({
        'id_usuario': '3f2a9c1e-0000-0000-0000-000000000003',
        'id_tienda': 2,
        'nombre_completo': 'Ana Torres',
        'correo': 'ana.torres@nevarafresh.com',
        'rol': 'cajero',
        'activo': false,
      });

      expect(usuario.activo, isFalse);
    });
  });
}