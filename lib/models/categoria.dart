class Categoria {
  final String id;
  final String nombre;

  const Categoria({
    required this.id,
    required this.nombre,
  });

  /// Crea una Categoria a partir de una fila de la tabla `categoria` de Supabase.
  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id_categoria'].toString(),
      nombre: map['nombre_categoria'] as String,
    );
  }
}
