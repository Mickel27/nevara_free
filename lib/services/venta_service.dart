import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/detalle_venta.dart';
import '../models/item_carrito.dart';
import '../models/venta.dart';
import 'manejo_errores.dart';
import 'servicio_exception.dart';

/// Registro y consulta de ventas en Supabase (F-02, F-10, F-11).
class VentaService {
  VentaService._();

  static final VentaService instancia = VentaService._();

  /// Venta con sus detalles, el nombre de cada producto y el del cajero
  /// (lo que espera `Venta.fromMap`).
  static const _conDetalles =
      '*, detalle_venta(*, producto(nombre_producto)), usuario(nombre_completo)';

  SupabaseClient get _db => Supabase.instance.client;

  /// Registra la venta con la función `registrar_venta` de 07_ventas.sql:
  /// la venta, sus detalles y el descuento de existencias se guardan juntos,
  /// o no se guarda nada (AD-06). El cajero es el usuario con sesión y el
  /// número de ticket lo asigna la base.
  /// Si no alcanza el stock: "No hay existencias suficientes para completar la venta".
  Future<Venta> registrar({
    required String idTienda,
    required List<ItemCarrito> items,
  }) async {
    if (items.isEmpty) {
      throw const ServicioException('La venta no tiene productos');
    }

    final dynamic respuesta;
    try {
      respuesta = await _db.rpc('registrar_venta', params: {
        'p_id_tienda': int.tryParse(idTienda) ?? idTienda,
        'p_items': [for (final item in items) item.toMap()],
      });
    } catch (e) {
      // Los mensajes de la función (código P0001) ya vienen en español.
      throw errorDeServicio(e);
    }

    // La función devuelve la fila de la venta. Los detalles se arman con el
    // carrito para no hacer otra consulta: si esa consulta fallara, la venta
    // ya estaría guardada y el cajero vería un error falso.
    final fila = Map<String, dynamic>.from(
      respuesta is List ? respuesta.first as Map : respuesta as Map,
    );
    return Venta(
      id: fila['id_venta'].toString(),
      numero: fila['numero_ticket'] as String,
      idTienda: fila['id_tienda'].toString(),
      idUsuario: fila['id_usuario'] as String,
      fechaHora: DateTime.parse(fila['fecha_hora'] as String).toLocal(),
      detalles: [
        for (final item in items)
          DetalleVenta(
            idProducto: item.producto.id,
            nombreProducto: item.producto.nombre,
            cantidad: item.cantidad,
            precioUnitario: item.producto.precio,
          ),
      ],
    );
  }

  /// Ventas de la más reciente a la más antigua.
  /// [idTienda] null = todas las tiendas; [dia] null = todos los días.
  Future<List<Venta>> listar({String? idTienda, DateTime? dia}) {
    return _consultar(idTienda: idTienda, dia: dia);
  }

  /// Ventas que registró un usuario en un día (F-11).
  Future<List<Venta>> deUsuario(String idUsuario, DateTime dia) {
    return _consultar(idUsuario: idUsuario, dia: dia);
  }

  Future<List<Venta>> _consultar({
    String? idTienda,
    String? idUsuario,
    DateTime? dia,
  }) async {
    try {
      var consulta = _db.from('venta').select(_conDetalles);
      if (idTienda != null) {
        consulta = consulta.eq('id_tienda', int.tryParse(idTienda) ?? idTienda);
      }
      if (idUsuario != null) {
        consulta = consulta.eq('id_usuario', idUsuario);
      }
      if (dia != null) {
        // El día va de 00:00 a 00:00 del día siguiente en la hora del
        // navegador; la base guarda la fecha en UTC.
        final inicio = DateTime(dia.year, dia.month, dia.day);
        final fin = DateTime(dia.year, dia.month, dia.day + 1);
        consulta = consulta
            .gte('fecha_hora', inicio.toUtc().toIso8601String())
            .lt('fecha_hora', fin.toUtc().toIso8601String());
      }
      final filas = await consulta
          .order('fecha_hora', ascending: false)
          // Los detalles en el orden en que se agregaron (en supabase-dart
          // order() es descendente si no se dice lo contrario).
          .order('id_detalle_venta', referencedTable: 'detalle_venta', ascending: true);
      return List.unmodifiable(filas.map(Venta.fromMap));
    } catch (e) {
      throw errorDeServicio(e);
    }
  }
}
