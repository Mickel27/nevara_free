import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/models/inventario.dart';
import 'package:proyectof_nevarafresh/models/producto.dart';
import 'package:proyectof_nevarafresh/widgets/tarjeta_producto.dart';

// Productos como llegan de Supabase (ids numéricos como texto), creados aquí
// y no tomados de los datos en memoria del prototipo.
const _leche = Producto(id: '1', sku: 'P001', nombre: 'Leche entera 1L', idCategoria: '1', precio: 4200, unidadMedida: 'und.');
const _pan = Producto(
  id: '4',
  sku: 'P004',
  nombre: 'Pan tajado 500 g',
  idCategoria: '6',
  precio: 6500,
  unidadMedida: 'und.',
  fotoPath: 'p004.jpg',
);

Widget _envolver(Widget hijo) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: 220, child: hijo))),
    );

void main() {
  testWidgets('F-02 CA-5: un producto agotado muestra "Sin stock" y no se puede agregar', (tester) async {
    var agregado = false;
    await tester.pumpWidget(_envolver(TarjetaProducto(
      producto: _pan,
      categoria: 'Panadería',
      existencias: 0,
      estado: EstadoStock.agotado,
      onAgregar: () => agregado = true,
    )));

    expect(find.text('Agotado'), findsOneWidget);
    expect(find.text('Sin stock'), findsOneWidget);
    await tester.tap(find.text('Sin stock'));
    expect(agregado, isFalse);
  });

  testWidgets('Un producto disponible se puede agregar', (tester) async {
    var agregado = false;
    await tester.pumpWidget(_envolver(TarjetaProducto(
      producto: _leche,
      categoria: 'Lácteos',
      existencias: 30,
      estado: EstadoStock.disponible,
      onAgregar: () => agregado = true,
    )));

    expect(find.text('Stock: 30'), findsOneWidget);
    await tester.tap(find.text('Agregar'));
    expect(agregado, isTrue);
  });

  testWidgets('F-13 CA-1: un producto con foto la muestra desde su URL', (tester) async {
    const url = 'https://ejemplo.supabase.co/storage/v1/object/public/productos/p004.jpg';
    await tester.pumpWidget(_envolver(TarjetaProducto(
      producto: _pan,
      categoria: 'Panadería',
      existencias: 12,
      estado: EstadoStock.disponible,
      urlFoto: url,
    )));

    final imagen = tester.widget<Image>(find.byType(Image));
    expect((imagen.image as NetworkImage).url, url);
    expect(find.byIcon(TarjetaProducto.iconoCategoria('Panadería')), findsNothing);
  });

  testWidgets('F-13 CA-2: un producto sin foto muestra el ícono', (tester) async {
    await tester.pumpWidget(_envolver(TarjetaProducto(
      producto: _leche,
      categoria: 'Lácteos',
      existencias: 30,
      estado: EstadoStock.disponible,
    )));

    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(TarjetaProducto.iconoCategoria('Lácteos')), findsOneWidget);
  });
}
