class Producto {
  final String id;

  /// Código visible, por ejemplo "P001". Único en la cadena.
  final String sku;
  final String nombre;
  final String idCategoria;

  /// Precio en pesos, sin decimales.
  final int precio;
  final String unidadMedida;
  final bool esPerecedero;

  /// Un producto eliminado queda inactivo (F-09).
  final bool activo;

  /// Ruta de la imagen en el bucket `productos` de Storage (F-13).
  final String? fotoPath;

  const Producto({
    required this.id,
    required this.sku,
    required this.nombre,
    required this.idCategoria,
    required this.precio,
    required this.unidadMedida,
    this.esPerecedero = false,
    this.activo = true,
    this.fotoPath,
  });

  /// Crea un Producto a partir de una fila de la tabla `producto` de Supabase.
  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id_producto'].toString(),
      sku: map['sku'] as String,
      nombre: map['nombre_producto'] as String,
      idCategoria: map['id_categoria'].toString(),
      precio: (map['precio_base'] as num).round(),
      unidadMedida: map['unidad_medida'] as String,
      esPerecedero: map['es_perecedero'] as bool? ?? false,
      activo: map['activo'] as bool? ?? true,
      fotoPath: map['foto_path'] as String?,
    );
  }

  /// Convierte el producto al mapa esperado por Supabase para insertar o actualizar.
  Map<String, dynamic> toMap() {
    return {
      'id_categoria': int.tryParse(idCategoria) ?? idCategoria,
      'sku': sku,
      'nombre_producto': nombre,
      'precio_base': precio,
      'unidad_medida': unidadMedida,
      'es_perecedero': esPerecedero,
      'activo': activo,
      'foto_path': fotoPath,
    };
  }

  Producto copyWith({
    String? id,
    String? sku,
    String? nombre,
    String? idCategoria,
    int? precio,
    String? unidadMedida,
    bool? esPerecedero,
    bool? activo,
    String? fotoPath,
    bool limpiarFoto = false,
  }) {
    return Producto(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      nombre: nombre ?? this.nombre,
      idCategoria: idCategoria ?? this.idCategoria,
      precio: precio ?? this.precio,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      esPerecedero: esPerecedero ?? this.esPerecedero,
      activo: activo ?? this.activo,
      fotoPath: limpiarFoto ? null : (fotoPath ?? this.fotoPath),
    );
  }
}
