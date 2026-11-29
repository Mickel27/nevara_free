import 'package:flutter/material.dart';
import '../models/tienda.dart';
import '../theme/app_colors.dart';
import '../widgets/boton_nf.dart';
import '../widgets/campo_texto.dart';
import '../widgets/logo.dart';
import '../widgets/selector.dart';

/// Formulario de registro de cajero (F-12), sin Scaffold.
/// Es Stateful solo por los controllers y la tienda elegida (estado de interfaz).
/// Entrega los datos a la Screen con [onRegistrar].
class RegistroPage extends StatefulWidget {
  final List<Tienda> tiendas;
  final bool cargandoTiendas;
  final bool cargando;
  final String? error;
  final void Function(String nombre, String correo, String contrasena, String idTienda) onRegistrar;
  final VoidCallback onVolver;
  final VoidCallback? onReintentarTiendas;

  const RegistroPage({
    super.key,
    required this.tiendas,
    required this.cargandoTiendas,
    required this.cargando,
    required this.error,
    required this.onRegistrar,
    required this.onVolver,
    this.onReintentarTiendas,
  });

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _contrasenaCtrl = TextEditingController();
  final _confirmacionCtrl = TextEditingController();
  Tienda? _tienda;

  String? _errorNombre;
  String? _errorCorreo;
  String? _errorContrasena;
  String? _errorConfirmacion;
  String? _errorTienda;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    _confirmacionCtrl.dispose();
    super.dispose();
  }

  void _registrar() {
    final nombre = _nombreCtrl.text.trim();
    final correo = _correoCtrl.text.trim();
    final contrasena = _contrasenaCtrl.text;
    final confirmacion = _confirmacionCtrl.text;

    setState(() {
      _errorNombre = nombre.isEmpty ? 'Escribe tu nombre completo' : null;
      _errorCorreo = !correo.contains('@') || !correo.contains('.') ? 'Escribe un correo válido' : null;
      _errorContrasena = contrasena.length < 6 ? 'La contraseña debe tener al menos 6 caracteres' : null;
      _errorConfirmacion = confirmacion != contrasena ? 'Las contraseñas no coinciden' : null;
      _errorTienda = _tienda == null ? 'Elige tu tienda' : null;
    });

    final hayErrores = [_errorNombre, _errorCorreo, _errorContrasena, _errorConfirmacion, _errorTienda]
        .any((e) => e != null);
    if (hayErrores) return;

    widget.onRegistrar(nombre, correo, contrasena, _tienda!.id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Logo(),
        const SizedBox(height: 24),
        const Text('Crear cuenta de cajero', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('Regístrate para vender en tu tienda', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        CampoTexto(
          etiqueta: 'Nombre completo',
          controller: _nombreCtrl,
          icono: Icons.person_outline,
          error: _errorNombre,
        ),
        const SizedBox(height: 16),
        CampoTexto(
          etiqueta: 'Correo electrónico',
          controller: _correoCtrl,
          sugerencia: 'nombre@nevarafresh.com',
          icono: Icons.mail_outline,
          tipoTeclado: TextInputType.emailAddress,
          error: _errorCorreo,
        ),
        const SizedBox(height: 16),
        CampoTexto(
          etiqueta: 'Contraseña',
          controller: _contrasenaCtrl,
          icono: Icons.lock_outline,
          oculto: true,
          error: _errorContrasena,
        ),
        const SizedBox(height: 16),
        CampoTexto(
          etiqueta: 'Confirmar contraseña',
          controller: _confirmacionCtrl,
          icono: Icons.lock_outline,
          oculto: true,
          error: _errorConfirmacion,
          onSubmitted: (_) => _registrar(),
        ),
        const SizedBox(height: 16),
        const Text(
          'Tienda',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        if (widget.cargandoTiendas)
          const LinearProgressIndicator()
        else if (widget.tiendas.isEmpty)
          Row(
            children: [
              const Expanded(
                child: Text('No se pudieron cargar las tiendas', style: TextStyle(color: AppColors.danger)),
              ),
              TextButton(onPressed: widget.onReintentarTiendas, child: const Text('Reintentar')),
            ],
          )
        else
          Selector<Tienda?>(
            valor: _tienda,
            opciones: [null, ...widget.tiendas],
            etiqueta: (t) => t == null ? 'Elige tu tienda' : t.nombreCompleto,
            onChanged: (t) => setState(() => _tienda = t),
            icono: Icons.storefront_outlined,
            ancho: double.infinity,
          ),
        if (_errorTienda != null) ...[
          const SizedBox(height: 6),
          Text(_errorTienda!, style: const TextStyle(fontSize: 12, color: AppColors.danger)),
        ],
        if (widget.error != null) ...[
          const SizedBox(height: 12),
          Text(widget.error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 20),
        BotonNF(
          texto: 'Registrarme',
          onPressed: widget.cargandoTiendas ? null : _registrar,
          cargando: widget.cargando,
          expandido: true,
          alto: 44,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('¿Ya tienes cuenta?', style: TextStyle(color: AppColors.textSecondary)),
            TextButton(
              onPressed: widget.cargando ? null : widget.onVolver,
              child: const Text('Iniciar sesión'),
            ),
          ],
        ),
      ],
    );
  }
}