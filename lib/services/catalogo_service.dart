import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/categoria.dart';
import '../models/producto.dart';
import '../models/tienda.dart';
import 'foto_service.dart';
import 'manejo_errores.dart';
import 'servicio_exception.dart';

/// Tiendas, categorías y productos conectados a Supabase (F-07, F-08, F-09, F-13).
class CatalogoService {
  CatalogoService._();

  static final CatalogoService instancia = CatalogoService._();

  SupabaseClient get _db => Supabase.instance.client;

  Future<List<Tienda>> tiendas() async {
    try {
      final filas = await _db.from('tienda').select().order('nombre_tienda');
      return filas.map(Tienda.fromMap).toList();
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  Future<List<Categoria>> categorias() async {
    try {
      final filas =
          await _db.from('categoria').select().order('nombre_categoria');
      return filas.map(Categoria.fromMap).toList();
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Solo productos activos, ordenados por SKU.
  Future<List<Producto>> productos() async {
    try {
      final filas = await _db
          .from('producto')
          .select()
          .eq('activo', true)
          .order('sku');
      return filas.map(Producto.fromMap).toList();
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Agrega un producto (subiendo [foto] si viene) y crea inventario en 0 por tienda.
  Future<Producto> agregar(Producto nuevo, {XFile? foto}) async {
    _validar(nuevo);
    try {
      var porGuardar = nuevo.copyWith(activo: true);
      if (foto != null) {
        final ruta = await FotoService.instancia.subir(foto);
        porGuardar = porGuardar.copyWith(fotoPath: ruta);
      }

      final fila = await _db
          .from('producto')
          .insert(porGuardar.toMap())
          .select()
          .single();
      final creado = Producto.fromMap(fila);

      final listaTiendas = await tiendas();
      if (listaTiendas.isNotEmpty) {
        final idProducto = int.tryParse(creado.id) ?? creado.id;
        await _db.from('inventario').insert([
          for (final tienda in listaTiendas)
            {
              'id_tienda': int.tryParse(tienda.id) ?? tienda.id,
              'id_producto': idProducto,
              'stock_actual': 0,
              'stock_minimo': 0,
            },
        ]);
      }

      return creado;
    } catch (e) {
      throw _traducirErrorProducto(e);
    }
  }

  /// Actualiza un producto existente (subiendo [foto] si viene una nueva).
  Future<Producto> editar(Producto editado, {XFile? foto}) async {
    _validar(editado);
    try {
      var porGuardar = editado;
      if (foto != null) {
        final ruta = await FotoService.instancia.subir(foto);
        porGuardar = porGuardar.copyWith(fotoPath: ruta);
      }

      final idProducto = int.tryParse(porGuardar.id) ?? porGuardar.id;
      final fila = await _db
          .from('producto')
          .update(porGuardar.toMap())
          .eq('id_producto', idProducto)
          .select()
          .single();
      return Producto.fromMap(fila);
    } catch (e) {
      throw _traducirErrorProducto(e);
    }
  }

  /// No borra: marca el producto como inactivo para conservar el historial.
  Future<void> eliminar(String idProducto) async {
    try {
      final id = int.tryParse(idProducto) ?? idProducto;
      await _db
          .from('producto')
          .update({'activo': false})
          .eq('id_producto', id);
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  ServicioException _traducirErrorProducto(Object e) {
    if (e is PostgrestException && e.code == '23505') {
      return const ServicioException('Ya existe un producto con ese código');
    }
    return errorDeServicio(e);
  }

  void _validar(Producto p) {
    if (p.sku.trim().isEmpty ||
        p.nombre.trim().isEmpty ||
        p.idCategoria.isEmpty ||
        p.unidadMedida.trim().isEmpty) {
      throw const ServicioException('Faltan datos obligatorios');
    }
    if (p.precio <= 0) {
      throw const ServicioException('El precio debe ser mayor que 0');
    }
  }
}
