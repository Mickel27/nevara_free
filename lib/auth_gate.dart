import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/usuario.dart';
import 'screens/admin_screen.dart';
import 'screens/cajero_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/servicio_exception.dart';

/// Decide qué pantalla mostrar según haya sesión y según el rol (F-01, AD-04).
/// Sin sesión: login. Con sesión: panel del administrador o del cajero.
/// Si la app se cierra sin cerrar sesión, al volver entra directo (F-01 A3).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = AuthService.instancia;

  /// Carga del usuario de la cuenta con sesión. Se guarda para no
  /// volver a consultar Supabase cada vez que el widget se redibuja.
  Future<Usuario?>? _carga;
  String? _idCuentaCargada;

  Future<Usuario?> _cargaPara(String idCuenta) {
    if (_carga == null || _idCuentaCargada != idCuenta) {
      _idCuentaCargada = idCuenta;
      _carga = _auth.cargarUsuarioActual();
    }
    return _carga!;
  }

  void _reintentar() {
    setState(() => _carga = null);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _auth.cambios,
      builder: (context, snapshot) {
        final sesion = snapshot.data?.session ?? _auth.sesion;

        if (sesion == null) {
          _carga = null;
          _idCuentaCargada = null;
          return const LoginScreen();
        }

        return FutureBuilder<Usuario?>(
          future: _cargaPara(sesion.user.id),
          builder: (context, resultado) {
            if (resultado.connectionState != ConnectionState.done) {
              return const _Cargando();
            }
            if (resultado.hasError) {
              final error = resultado.error;
              return _ErrorDeCarga(
                mensaje: error is ServicioException
                    ? error.mensaje
                    : 'No se pudo cargar tu cuenta.',
                onReintentar: _reintentar,
                onCerrarSesion: _auth.cerrarSesion,
              );
            }

            final usuario = resultado.data;
            if (usuario == null || !usuario.activo) {
              // Cuenta sin perfil o inactiva: se cierra la sesión y vuelve al login.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _auth.cerrarSesion();
              });
              return const _Cargando();
            }

            return usuario.rol == Rol.administrador
                ? const AdminScreen()
                : const CajeroScreen();
          },
        );
      },
    );
  }
}

class _Cargando extends StatelessWidget {
  const _Cargando();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorDeCarga extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;
  final VoidCallback onCerrarSesion;

  const _ErrorDeCarga({
    required this.mensaje,
    required this.onReintentar,
    required this.onCerrarSesion,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onReintentar, child: const Text('Reintentar')),
            TextButton(onPressed: onCerrarSesion, child: const Text('Cerrar sesión')),
          ],
        ),
      ),
    );
  }
}