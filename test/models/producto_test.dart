import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/producto.dart';

void main() {
  group('Producto.fromMap', () {
    test('producto con foto', () {
      final producto = Producto.fromMap({
        'id_producto': 12,
        'id_categoria': 3,
        'sku': 'P001',
        'nombre_producto': 'Leche Entera 1L',
        'precio_base': 4500.0,
        'unidad_medida': 'unidad',
        'es_perecedero': true,
        'activo': true,
        'foto_path': '1732800000000_leche.png',
      });

      expect(producto.id, '12');
      expect(producto.idCategoria, '3');
      expect(producto.sku, 'P001');
      expect(producto.nombre, 'Leche Entera 1L');
      expect(producto.precio, 4500);
      expect(producto.unidadMedida, 'unidad');
      expect(producto.esPerecedero, isTrue);
      expect(producto.activo, isTrue);
      expect(producto.fotoPath, '1732800000000_leche.png');
    });

    test('producto sin foto', () {
      final producto = Producto.fromMap({
        'id_producto': 5,
        'id_categoria': 1,
        'sku': 'P002',
        'nombre_producto': 'Arroz Blanco 1kg',
        'precio_base': 3800,
        'unidad_medida': 'kg',
        'es_perecedero': false,
        'activo': true,
        'foto_path': null,
      });

      expect(producto.id, '5');
      expect(producto.precio, 3800);
      expect(producto.esPerecedero, isFalse);
      expect(producto.fotoPath, isNull);
    });
  });

  group('Producto.toMap', () {
    test('serializa con fotoPath', () {
      const producto = Producto(
        id: '12',
        sku: 'P001',
        nombre: 'Leche Entera 1L',
        idCategoria: '3',
        precio: 4500,
        unidadMedida: 'unidad',
        esPerecedero: true,
        activo: true,
        fotoPath: '1732800000000_leche.png',
      );

      expect(producto.toMap(), {
        'id_categoria': 3,
        'sku': 'P001',
        'nombre_producto': 'Leche Entera 1L',
        'precio_base': 4500,
        'unidad_medida': 'unidad',
        'es_perecedero': true,
        'activo': true,
        'foto_path': '1732800000000_leche.png',
      });
    });

    test('serializa sin fotoPath', () {
      const producto = Producto(
        id: '5',
        sku: 'P002',
        nombre: 'Arroz Blanco 1kg',
        idCategoria: '1',
        precio: 3800,
        unidadMedida: 'kg',
      );

      expect(producto.toMap()['foto_path'], isNull);
      expect(producto.toMap()['activo'], isTrue);
    });
  });

  group('Producto.copyWith', () {
    test('actualiza y limpia fotoPath', () {
      const base = Producto(
        id: '1',
        sku: 'P001',
        nombre: 'Leche',
        idCategoria: '1',
        precio: 4500,
        unidadMedida: 'unidad',
      );

      final conFoto = base.copyWith(fotoPath: 'foto.png');
      expect(conFoto.fotoPath, 'foto.png');

      final sinFoto = conFoto.copyWith(limpiarFoto: true);
      expect(sinFoto.fotoPath, isNull);
    });
  });
}
