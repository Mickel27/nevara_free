import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/inventario.dart';
import 'manejo_errores.dart';
import 'servicio_exception.dart';

/// Existencias por tienda conectadas a Supabase (F-03, F-05, F-06, F-08).
class InventarioService {
  InventarioService._();

  static final InventarioService instancia = InventarioService._();

  SupabaseClient get _db => Supabase.instance.client;

  /// Inventario de una tienda, solo productos activos.
  Future<List<Inventario>> deTienda(String idTienda) async {
    try {
      final tienda = int.tryParse(idTienda) ?? idTienda;
      final filas = await _db
          .from('inventario')
          .select('*, producto!inner(activo)')
          .eq('id_tienda', tienda)
          .eq('producto.activo', true);
      return filas.map(Inventario.fromMap).toList();
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Inventario de todas las tiendas, solo productos activos.
  Future<List<Inventario>> todos() async {
    try {
      final filas = await _db
          .from('inventario')
          .select('*, producto!inner(activo)')
          .eq('producto.activo', true);
      return filas.map(Inventario.fromMap).toList();
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Suma unidades solo en esa tienda y guarda la reposición en una transacción (F-06, AD-05).
  Future<Inventario> reponer({
    required String idTienda,
    required String idProducto,
    required int unidades,
  }) async {
    if (unidades <= 0) {
      throw const ServicioException('Las unidades deben ser mayores que 0');
    }
    try {
      final fila = await _db.rpc(
        'reponer_existencias',
        params: {
          'p_id_tienda': int.tryParse(idTienda) ?? idTienda,
          'p_id_producto': int.tryParse(idProducto) ?? idProducto,
          'p_unidades': unidades,
        },
      );
      return Inventario.fromMap(Map<String, dynamic>.from(fila as Map));
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Cambia el mínimo de un producto solo en esa tienda (F-08).
  Future<Inventario> cambiarMinimo({
    required String idTienda,
    required String idProducto,
    required int minimo,
  }) async {
    if (minimo < 0) {
      throw const ServicioException('El mínimo no puede ser negativo');
    }
    try {
      final fila = await _db
          .from('inventario')
          .update({
            'stock_minimo': minimo,
            'ultima_actualizacion': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id_tienda', int.tryParse(idTienda) ?? idTienda)
          .eq('id_producto', int.tryParse(idProducto) ?? idProducto)
          .select()
          .single();
      return Inventario.fromMap(fila);
    } catch (e) {
      throw errorDeServicio(e);
    }
  }
}
