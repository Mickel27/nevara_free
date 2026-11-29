import 'package:flutter/material.dart';
import '../models/tienda.dart';
import '../pages/registro_page.dart';
import '../services/auth_service.dart';
import '../services/servicio_exception.dart';
import '../theme/app_colors.dart';

/// Pantalla de registro de cajero (F-12). Guarda las tiendas, si está
/// cargando y el último error; llama a AuthService.registrar.
class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _auth = AuthService.instancia;

  List<Tienda> _tiendas = [];
  bool _cargandoTiendas = true;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarTiendas();
  }

  Future<void> _cargarTiendas() async {
    setState(() {
      _cargandoTiendas = true;
      _error = null;
    });
    try {
      final tiendas = await _auth.tiendasParaRegistro();
      if (!mounted) return;
      setState(() => _tiendas = tiendas);
    } on ServicioException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.mensaje);
    } finally {
      if (mounted) setState(() => _cargandoTiendas = false);
    }
  }

  Future<void> _registrar(String nombre, String correo, String contrasena, String idTienda) async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await _auth.registrar(
        nombre: nombre,
        correo: correo,
        contrasena: contrasena,
        idTienda: idTienda,
      );
      if (!mounted) return;
      // Ya hay sesión: se vuelve a la primera ruta ('/'), donde el AuthGate
      // muestra el punto de venta de la tienda elegida.
      Navigator.popUntil(context, (ruta) => ruta.isFirst);
    } on ServicioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.mensaje;
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: RegistroPage(
              tiendas: _tiendas,
              cargandoTiendas: _cargandoTiendas,
              cargando: _cargando,
              error: _error,
              onRegistrar: _registrar,
              onVolver: () => Navigator.pop(context),
              onReintentarTiendas: _cargarTiendas,
            ),
          ),
        ),
      ),
    );
  }
}