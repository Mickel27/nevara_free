import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:proyectof_nevarafresh/services/manejo_errores.dart';
import 'package:proyectof_nevarafresh/services/servicio_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mensajeDeError', () {
    test('un ServicioException conserva su mensaje', () {
      expect(
        mensajeDeError(const ServicioException('Tu cuenta está inactiva')),
        'Tu cuenta está inactiva',
      );
    });

    test('credenciales equivocadas (F-01 CA-4)', () {
      const error = AuthException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      );
      expect(mensajeDeError(error), MensajesError.credenciales);
    });

    test('correo ya registrado (F-12 CA-3)', () {
      const error = AuthException(
        'User already registered',
        statusCode: '422',
        code: 'user_already_exists',
      );
      expect(mensajeDeError(error), MensajesError.correoRegistrado);
    });

    test('Auth sin conexión', () {
      expect(
        mensajeDeError(AuthRetryableFetchException()),
        MensajesError.sinConexion,
      );
    });

    test('valor repetido en la base de datos', () {
      const error = PostgrestException(
        message: 'duplicate key value violates unique constraint',
        code: '23505',
      );
      expect(mensajeDeError(error), MensajesError.duplicado);
    });

    test('RLS bloquea la operación', () {
      const error = PostgrestException(
        message: 'new row violates row-level security policy',
        code: '42501',
      );
      expect(mensajeDeError(error), MensajesError.sinPermiso);
    });

    test('mensaje propio de una función SQL', () {
      const error = PostgrestException(
        message: 'No hay existencias suficientes para completar la venta',
        code: 'P0001',
      );
      expect(
        mensajeDeError(error),
        'No hay existencias suficientes para completar la venta',
      );
    });

    test('falla al subir una foto (F-13 CA-5)', () {
      const error = StorageException('Payload too large', statusCode: '413');
      expect(mensajeDeError(error), MensajesError.foto);
    });

    test('sin conexión en el navegador', () {
      expect(
        mensajeDeError(Exception('ClientException: Failed to fetch')),
        MensajesError.sinConexion,
      );
      expect(
        mensajeDeError(TimeoutException('tiempo agotado')),
        MensajesError.sinConexion,
      );
    });

    test('error desconocido', () {
      expect(mensajeDeError(StateError('algo raro')), MensajesError.inesperado);
    });
  });

  test('errorDeServicio envuelve el mensaje en un ServicioException', () {
    const error = PostgrestException(message: 'duplicate', code: '23505');
    final resultado = errorDeServicio(error);
    expect(resultado, isA<ServicioException>());
    expect(resultado.mensaje, MensajesError.duplicado);
  });
}