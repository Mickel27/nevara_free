import 'package:flutter/material.dart';
import '../auth_gate.dart';
import '../screens/admin_screen.dart';
import '../screens/cajero_screen.dart';
import '../screens/registro_screen.dart';

/// Rutas con nombre solo entre pantallas completas.
/// Las secciones de cada rol no son rutas: son posiciones del IndexedStack.
/// La ruta '/' abre el AuthGate, que muestra el login o el panel del rol
/// según haya sesión (F-01).
class AppRoutes {
  static const String login = '/';
  static const String admin = '/admin';
  static const String cajero = '/cajero';
  static const String registro = '/registro';

  static Map<String, WidgetBuilder> get routes => {
        login: (context) => const AuthGate(),
        admin: (context) => const AdminScreen(),
        cajero: (context) => const CajeroScreen(),
        registro: (context) => const RegistroScreen(),
      };
}