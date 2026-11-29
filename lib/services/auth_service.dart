import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/tienda.dart';
import '../models/usuario.dart';
import 'manejo_errores.dart';
import 'memoria_datos.dart';
import 'servicio_exception.dart';

/// Registro, inicio y cierre de sesión con Supabase Auth (F-01, F-12).
/// El rol y la tienda del usuario se leen de la tabla `usuario` (AD-03).
class AuthService {
  AuthService._();

  static final AuthService instancia = AuthService._();

  static const _tabla = 'usuario';

  /// Cuentas de demostración (F-01 A1). Se crean en Supabase con 04_auth.sql.
  static const correoDemoAdmin = 'laura.gomez@nevarafresh.com';
  static const correoDemoCajero = 'carlos.ruiz@nevarafresh.com';
  static const contrasenaDemo = 'nevara123';

  GoTrueClient get _auth => Supabase.instance.client.auth;
  SupabaseClient get _db => Supabase.instance.client;

  Usuario? _usuarioActual;

  /// Usuario con sesión, ya cargado desde la tabla `usuario`.
  Usuario? get usuarioActual => _usuarioActual;

  /// Sesión guardada por Supabase (null si nadie inició sesión).
  Session? get sesion => _auth.currentSession;

  /// Avisa cada vez que alguien inicia o cierra sesión.
  Stream<AuthState> get cambios => _auth.onAuthStateChange;

  Future<Usuario> iniciarSesion(String correo, String contrasena) async {
    try {
      await _auth.signInWithPassword(
        email: correo.trim().toLowerCase(),
        password: contrasena,
      );
    } catch (e) {
      throw errorDeServicio(e);
    }
    return _cargarOFallar();
  }

  /// Crea una cuenta de cajero (F-12). El trigger de 04_auth.sql
  /// crea su fila en `usuario` con el nombre y la tienda enviados aquí.
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required String idTienda,
  }) async {
    try {
      await _auth.signUp(
        email: correo.trim().toLowerCase(),
        password: contrasena,
        data: {
          'nombre_completo': nombre.trim(),
          'id_tienda': int.tryParse(idTienda) ?? idTienda,
        },
      );
    } catch (e) {
      throw errorDeServicio(e);
    }
    return _cargarOFallar();
  }

  Future<Usuario> entrarDemo(Rol rol) => iniciarSesion(
        rol == Rol.administrador ? correoDemoAdmin : correoDemoCajero,
        contrasenaDemo,
      );

  /// Tiendas para el formulario de registro (F-12). Se leen sin sesión,
  /// gracias a la política para anónimos de 04_auth.sql.
  Future<List<Tienda>> tiendasParaRegistro() async {
    try {
      final filas = await _db
          .from('tienda')
          .select('id_tienda, nombre_tienda, ciudad')
          .order('nombre_tienda');
      return [
        for (final fila in filas)
          Tienda(
            id: fila['id_tienda'].toString(),
            nombre: fila['nombre_tienda'] as String,
            ciudad: fila['ciudad'] as String,
          ),
      ];
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Lee la fila de `usuario` del que tiene sesión. Null si no hay sesión
  /// o si su cuenta no tiene fila.
  Future<Usuario?> cargarUsuarioActual() async {
    final cuenta = _auth.currentUser;
    if (cuenta == null) {
      _usuarioActual = null;
      return null;
    }
    try {
      final fila = await _db
          .from(_tabla)
          .select()
          .eq('id_usuario', cuenta.id)
          .maybeSingle();
      _usuarioActual = fila == null ? null : Usuario.fromMap(fila);
      return _usuarioActual;
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  Future<void> cerrarSesion() async {
    _usuarioActual = null;
    try {
      await _auth.signOut();
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Nombre de un usuario por su id, para el historial de ventas.
  /// TEMPORAL: mientras las ventas sigan en memoria (las cambia ventas, PLAN-006).
  String nombreDe(String idUsuario) {
    final u = MemoriaDatos.instancia.usuarios.where((u) => u.id == idUsuario);
    return u.isEmpty ? '—' : u.first.nombre;
  }

  /// Después de iniciar sesión o registrarse: carga el usuario y revisa
  /// que tenga fila y que esté activo.
  Future<Usuario> _cargarOFallar() async {
    final usuario = await cargarUsuarioActual();
    if (usuario == null) {
      await cerrarSesion();
      throw const ServicioException(
        'Tu cuenta no tiene un perfil en NevaraFresh. Habla con el administrador.',
      );
    }
    if (!usuario.activo) {
      await cerrarSesion();
      throw const ServicioException('Tu cuenta está inactiva');
    }
    return usuario;
  }
}