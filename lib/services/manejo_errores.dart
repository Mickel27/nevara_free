import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'servicio_exception.dart';

/// Mensajes que ve el usuario cuando algo falla (RNF-02, RNF-06).
class MensajesError {
  MensajesError._();

  static const sinConexion =
      'No hay conexión con el servidor. Intenta de nuevo.';
  static const credenciales = 'Correo o contraseña incorrectos';
  static const correoRegistrado = 'Ese correo ya está registrado';
  static const contrasenaDebil =
      'La contraseña debe tener al menos 6 caracteres';
  static const sesionExpirada = 'Tu sesión expiró. Inicia sesión de nuevo.';
  static const autenticacion =
      'No se pudo completar el inicio de sesión. Intenta de nuevo.';
  static const sinPermiso = 'No tienes permiso para hacer esta operación.';
  static const duplicado = 'Ya existe un registro con esos datos.';
  static const relacionado =
      'No se puede completar porque el registro está relacionado con otros datos.';
  static const foto = 'No se pudo subir la foto. Intenta de nuevo.';
  static const inesperado = 'Ocurrió un error inesperado. Intenta de nuevo.';
}

/// Traduce cualquier error de Supabase o de red a un mensaje en español (AD-10).
String mensajeDeError(Object error) {
  if (error is ServicioException) return error.mensaje;
  if (error is AuthException) return _deAuth(error);
  if (error is PostgrestException) return _deBaseDeDatos(error);
  if (error is StorageException) return MensajesError.foto;
  if (_esDeRed(error)) return MensajesError.sinConexion;
  return MensajesError.inesperado;
}

/// Atajo para los servicios: `throw errorDeServicio(e);`
ServicioException errorDeServicio(Object error) =>
    ServicioException(mensajeDeError(error));

String _deAuth(AuthException e) {
  if (e is AuthRetryableFetchException) return MensajesError.sinConexion;

  final codigo = e.code ?? '';
  final mensaje = e.message.toLowerCase();

  if (codigo == 'invalid_credentials' ||
      mensaje.contains('invalid login credentials')) {
    return MensajesError.credenciales;
  }
  if (codigo == 'user_already_exists' ||
      codigo == 'email_exists' ||
      mensaje.contains('already registered')) {
    return MensajesError.correoRegistrado;
  }
  if (codigo == 'weak_password') return MensajesError.contrasenaDebil;
  if (e is AuthSessionMissingException ||
      codigo == 'session_not_found' ||
      codigo == 'bad_jwt') {
    return MensajesError.sesionExpirada;
  }
  return MensajesError.autenticacion;
}

String _deBaseDeDatos(PostgrestException e) {
  switch (e.code) {
    case '23505': // valor repetido en una columna unique
      return MensajesError.duplicado;
    case '23503': // llave foranea: el registro esta en uso
      return MensajesError.relacionado;
    case '42501': // RLS: no hay politica que lo permita
      return MensajesError.sinPermiso;
    case 'PGRST301':
    case 'PGRST303': // token de sesion vencido
      return MensajesError.sesionExpirada;
    case 'P0001': // raise exception de nuestras funciones SQL (ya en español)
      return e.message;
    default:
      return MensajesError.inesperado;
  }
}

bool _esDeRed(Object error) {
  if (error is TimeoutException) return true;
  final texto = error.toString();
  return texto.contains('SocketException') ||
      texto.contains('ClientException') ||
      texto.contains('Failed to fetch') ||
      texto.contains('XMLHttpRequest');
}