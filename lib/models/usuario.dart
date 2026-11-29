enum Rol { administrador, cajero }

class Usuario {
  final String id;
  final String nombre;
  final String correo;
  final Rol rol;

  /// Tienda del cajero. El administrador no tiene tienda fija (null).
  final String? idTienda;
  final bool activo;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    this.idTienda,
    this.activo = true,
  });

  /// Crea un Usuario a partir de una fila de la tabla `usuario` de Supabase.
  /// El administrador no tiene tienda, así que `id_tienda` puede venir nulo.
  factory Usuario.fromMap(Map<String, dynamic> map) {
    final idTienda = map['id_tienda'];
    return Usuario(
      id: map['id_usuario'] as String,
      nombre: map['nombre_completo'] as String,
      correo: map['correo'] as String,
      rol: map['rol'] == 'administrador' ? Rol.administrador : Rol.cajero,
      idTienda: idTienda?.toString(),
      activo: map['activo'] as bool? ?? true,
    );
  }

  /// "Laura Gómez" -> "LG".
  String get iniciales {
    final partes = nombre.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes[0][0] + partes[1][0]).toUpperCase();
  }

  String get rolTexto => rol == Rol.administrador ? 'Administrador' : 'Cajero';
}