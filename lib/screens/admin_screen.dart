import 'package:flutter/material.dart';
import '../models/categoria.dart';
import '../models/inventario.dart';
import '../models/producto.dart';
import '../models/resumen.dart';
import '../models/tienda.dart';
import '../models/usuario.dart';
import '../models/venta.dart';
import '../pages/dashboard_page.dart';
import '../pages/historial_ventas_page.dart';
import '../pages/inventario_page.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/catalogo_service.dart';
import '../services/foto_service.dart';
import '../services/inventario_service.dart';
import '../services/manejo_errores.dart';
import '../services/resumen_service.dart';
import '../services/servicio_exception.dart';
import '../services/venta_service.dart';
import '../widgets/barra_superior.dart';
import '../widgets/estado_error.dart';
import '../widgets/item_menu.dart';
import '../widgets/menu_lateral.dart';
import '../widgets/modal_nf.dart';
import '../widgets/notificacion.dart';
import '../widgets/producto_form.dart';
import '../widgets/reponer_form.dart';
import '../widgets/selector.dart';

/// Screen anfitriona del administrador (F-04 a F-10).
/// Aquí vive el estado: tiendas, catálogo, inventario, ventas y filtros.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const _menu = [
    ItemMenuData(icono: Icons.grid_view_rounded, texto: 'Dashboard'),
    ItemMenuData(icono: Icons.inventory_2_outlined, texto: 'Inventario'),
    ItemMenuData(icono: Icons.history, texto: 'Historial de ventas'),
  ];
  static const _porPagina = 10;

  // ---- Estado ----
  Usuario? _usuario;
  int _indice = 0;
  bool _cargando = true;
  String? _error;
  List<Tienda> _tiendas = [];
  List<Categoria> _categorias = [];
  List<Producto> _productos = [];
  List<Inventario> _inventario = [];
  List<Venta> _ventas = [];

  // Resumen del Dashboard (F-04): lo calcula la base de datos y tiene
  // su propia carga y su propio error, así un fallo aquí no tapa el resto.
  Resumen? _resumen;
  bool _cargandoResumen = true;
  String? _errorResumen;

  // Historial (F-10): ventas del día elegido, con su propia carga y su
  // propio error, para que un fallo aquí no tape el inventario.
  bool _cargandoHistorial = true;
  String? _errorHistorial;

  String? _tiendaDashboard; // null = todas
  String _tiendaInventario = '';
  String _busquedaInventario = '';
  String? _categoriaInventario;
  int _pagina = 1;
  String _busquedaHistorial = '';
  String? _tiendaHistorial;
  int _diasAtrasHistorial = 0;

  @override
  void initState() {
    super.initState();
    final usuario = AuthService.instancia.usuarioActual;
    if (usuario == null || usuario.rol != Rol.administrador) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
      });
      return;
    }
    _usuario = usuario;
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    _cargarHistorial();
    try {
      final tiendas = await CatalogoService.instancia.tiendas();
      final categorias = await CatalogoService.instancia.categorias();
      await _recargar();
      if (!mounted) return;
      setState(() {
        _tiendas = tiendas;
        _categorias = categorias;
        if (tiendas.isNotEmpty) _tiendaInventario = tiendas.first.id;
        _cargando = false;
      });
    } on ServicioException {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar el inventario';
        _cargando = false;
      });
    }
  }

  /// Vuelve a pedir productos e inventario (después de cada acción).
  /// Las ventas no cambian con estas acciones: las pide [_cargarHistorial].
  Future<void> _recargar() async {
    final productos = await CatalogoService.instancia.productos();
    final inventario = await InventarioService.instancia.todos();
    if (!mounted) return;
    setState(() {
      _productos = productos;
      _inventario = inventario;
    });
    // Después de cada acción (reponer, agregar, editar, eliminar) el
    // resumen también cambia: se vuelve a pedir a Supabase.
    _cargarResumen();
  }

  /// Pide el resumen de la cadena, o de la tienda elegida en el selector (F-04 A1).
  Future<void> _cargarResumen() async {
    final tienda = _tiendaDashboard;
    setState(() {
      _cargandoResumen = true;
      _errorResumen = null;
    });
    try {
      final resumen = await ResumenService.instancia.cargar(idTienda: tienda);
      // Si mientras tanto se eligió otra tienda, esta respuesta ya no sirve.
      if (!mounted || tienda != _tiendaDashboard) return;
      setState(() {
        _resumen = resumen;
        _cargandoResumen = false;
      });
    } on ServicioException {
      if (!mounted || tienda != _tiendaDashboard) return;
      setState(() {
        _errorResumen = 'No se pudo cargar el resumen';
        _cargandoResumen = false;
      });
    }
  }

  /// Pide a Supabase las ventas del día elegido, de todas las tiendas (F-10).
  /// Se llama al abrir el panel, al cambiar el día y al volver a entrar al
  /// historial, así una venta recién registrada aparece (F-10, reglas).
  Future<void> _cargarHistorial() async {
    final dias = _diasAtrasHistorial;
    setState(() {
      _ventas = [];
      _cargandoHistorial = true;
      _errorHistorial = null;
    });
    try {
      final hoy = DateTime.now();
      final ventas = await VentaService.instancia.listar(
        dia: DateTime(hoy.year, hoy.month, hoy.day - dias),
      );
      // Si mientras tanto se eligió otro día, esta respuesta ya no sirve.
      if (!mounted || dias != _diasAtrasHistorial) return;
      setState(() {
        _ventas = ventas;
        _cargandoHistorial = false;
      });
    } catch (_) {
      if (!mounted || dias != _diasAtrasHistorial) return;
      setState(() {
        _errorHistorial = 'No se pudo cargar el historial';
        _cargandoHistorial = false;
      });
    }
  }

  Map<String, Producto> get _productosMap => {for (final p in _productos) p.id: p};
  Map<String, String> get _nombresCategoria => {for (final c in _categorias) c.id: c.nombre};
  Map<String, Tienda> get _tiendasMap => {for (final t in _tiendas) t.id: t};

  // ---- Acciones (las Pages solo avisan) ----

  Future<void> _reponer(Inventario inv) async {
    final producto = _productosMap[inv.idProducto];
    final tienda = _tiendasMap[inv.idTienda];
    if (producto == null || tienda == null) return;
    final unidades = await showDialog<int>(
      context: context,
      builder: (_) => ReponerForm(
        producto: producto,
        inventario: inv,
        nombreTienda: tienda.nombre,
      ),
    );
    if (unidades == null || !mounted) return;
    try {
      final r = await InventarioService.instancia.reponer(
        idTienda: inv.idTienda,
        idProducto: inv.idProducto,
        unidades: unidades,
      );
      await _recargar();
      if (!mounted) return;
      mostrarNotificacion(
        context,
        titulo: 'Stock actualizado',
        detalle: '${producto.nombre}: ${inv.existencias} → ${r.existencias} und.',
      );
    } on ServicioException {
      if (!mounted) return;
      mostrarError(context, 'No se pudo registrar la reposición');
    }
  }

  Future<void> _agregarProducto() async {
    final resultado = await showDialog<ResultadoProductoForm>(
      context: context,
      builder: (_) => ProductoForm(
        categorias: _categorias,
        skusUsados: [for (final p in _productos) p.sku],
      ),
    );
    if (resultado == null || !mounted) return;
    setState(() => _cargando = true);
    try {
      final p = await CatalogoService.instancia.agregar(
        resultado.producto,
        foto: resultado.foto,
      );
      await _recargar();
      if (!mounted) return;
      mostrarNotificacion(context, titulo: 'Producto agregado', detalle: '${p.nombre} · 0 und. en cada tienda');
    } on ServicioException catch (e) {
      if (!mounted) return;
      final mostrarDirecto =
          e.mensaje == 'Ya existe un producto con ese código' ||
          e.mensaje == MensajesError.foto;
      mostrarError(context, mostrarDirecto ? e.mensaje : 'No se pudo agregar el producto');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _editarProducto(Inventario inv) async {
    final producto = _productosMap[inv.idProducto];
    if (producto == null) return;
    final urlFotoInicial = producto.fotoPath != null && producto.fotoPath!.isNotEmpty
        ? FotoService.instancia.urlPublica(producto.fotoPath!)
        : null;
    final resultado = await showDialog<ResultadoProductoForm>(
      context: context,
      builder: (_) => ProductoForm(
        inicial: producto,
        minimoInicial: inv.minimo,
        nombreTienda: _tiendasMap[inv.idTienda]?.nombre,
        urlFotoInicial: urlFotoInicial,
        categorias: _categorias,
        skusUsados: [for (final p in _productos) if (p.id != producto.id) p.sku],
      ),
    );
    if (resultado == null || !mounted) return;
    setState(() => _cargando = true);
    try {
      await CatalogoService.instancia.editar(
        resultado.producto,
        foto: resultado.foto,
      );
      final minimo = resultado.minimo;
      if (minimo != null && minimo != inv.minimo) {
        await InventarioService.instancia.cambiarMinimo(
          idTienda: inv.idTienda,
          idProducto: inv.idProducto,
          minimo: minimo,
        );
      }
      await _recargar();
      if (!mounted) return;
      mostrarNotificacion(context, titulo: 'Producto actualizado', detalle: resultado.producto.nombre);
    } on ServicioException catch (e) {
      if (!mounted) return;
      final mostrarDirecto =
          e.mensaje == 'Ya existe un producto con ese código' ||
          e.mensaje == MensajesError.foto;
      mostrarError(context, mostrarDirecto ? e.mensaje : 'No se pudo actualizar el producto');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _eliminarProducto(Inventario inv) async {
    final producto = _productosMap[inv.idProducto];
    if (producto == null) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => ModalNF(
        titulo: 'Eliminar producto',
        descripcion: '¿Eliminar ${producto.nombre}? Dejará de aparecer en todas las tiendas.',
        textoConfirmar: 'Eliminar',
        peligro: true,
      ),
    );
    if (confirmado != true || !mounted) return;
    setState(() => _cargando = true);
    try {
      await CatalogoService.instancia.eliminar(producto.id);
      await _recargar();
      if (!mounted) return;
      mostrarNotificacion(context, titulo: 'Producto eliminado', detalle: producto.nombre);
    } on ServicioException {
      if (!mounted) return;
      mostrarError(context, 'No se pudo eliminar el producto');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _cerrarSesion() async {
    try {
      await AuthService.instancia.cerrarSesion();
    } on ServicioException catch (e) {
      if (!mounted) return;
      mostrarError(context, e.mensaje);
      return;
    }
    if (!mounted) return;
    // Vuelve a '/' (el AuthGate, que ya no ve sesión y muestra el login)
    // y borra la pila: "atrás" no regresa al panel (F-01 CA-5).
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
  }

  // ---- Interfaz ----

  @override
  Widget build(BuildContext context) {
    final usuario = _usuario;
    if (usuario == null) return const Scaffold(body: SizedBox.shrink());

    const titulos = ['Dashboard', 'Gestión de inventario', 'Historial de ventas'];
    const subtitulos = ['Resumen general de la cadena', 'Stock independiente por tienda', 'Transacciones registradas en todas las tiendas'];

    return Scaffold(
      body: Row(
        children: [
          MenuLateral(
            items: _menu,
            seleccionado: _indice,
            onSeleccionar: (i) {
              setState(() => _indice = i);
              if (i == 2) _cargarHistorial();
            },
            usuario: usuario,
            descripcionUsuario: usuario.rolTexto,
            onCerrarSesion: _cerrarSesion,
          ),
          Expanded(
            child: Column(
              children: [
                BarraSuperior(
                  titulo: titulos[_indice],
                  subtitulo: subtitulos[_indice],
                  fecha: DateTime.now(),
                  selectorTienda: _indice == 0 && _tiendas.isNotEmpty
                      ? Selector<String?>(
                          valor: _tiendaDashboard,
                          opciones: [null, for (final t in _tiendas) t.id],
                          etiqueta: (id) => id == null ? 'Todas las tiendas' : _tiendasMap[id]!.nombre,
                          onChanged: (id) {
                            setState(() => _tiendaDashboard = id);
                            _cargarResumen();
                          },
                        )
                      : null,
                ),
                Expanded(child: _contenido()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_error != null) return EstadoError(mensaje: _error!, onReintentar: _cargar);

    return IndexedStack(
      index: _indice,
      children: [
        _dashboard(),
        _inventarioPage(),
        _historial(),
      ],
    );
  }

  /// El Dashboard solo muestra el resumen que trae ResumenService:
  /// los totales ya vienen calculados por las vistas de la base (F-04).
  Widget _dashboard() {
    return DashboardPage(
      resumen: _resumen,
      cargando: _cargandoResumen,
      error: _errorResumen,
      ciudadFiltrada: _tiendaDashboard == null ? null : _tiendasMap[_tiendaDashboard]?.ciudad,
      onReintentar: _cargarResumen,
      onVerInventario: () => setState(() {
        _indice = 1;
        if (_tiendaDashboard != null) _tiendaInventario = _tiendaDashboard!;
      }),
    );
  }

  Widget _inventarioPage() {
    final productos = _productosMap;
    final texto = _busquedaInventario.trim().toLowerCase();
    final deTienda = _inventario.where((i) => i.idTienda == _tiendaInventario && productos.containsKey(i.idProducto));
    final filtradas = deTienda.where((i) {
      final p = productos[i.idProducto]!;
      final porTexto = texto.isEmpty || p.nombre.toLowerCase().contains(texto) || p.sku.toLowerCase().contains(texto);
      return porTexto && (_categoriaInventario == null || p.idCategoria == _categoriaInventario);
    }).toList()
      ..sort((a, b) => productos[a.idProducto]!.sku.compareTo(productos[b.idProducto]!.sku));

    final totalPaginas = filtradas.isEmpty ? 1 : (filtradas.length / _porPagina).ceil();
    final pagina = _pagina.clamp(1, totalPaginas);
    final pag = filtradas.skip((pagina - 1) * _porPagina).take(_porPagina).toList();

    return InventarioPage(
      filas: pag,
      productos: productos,
      nombresCategoria: _nombresCategoria,
      categorias: _categorias,
      categoriaSeleccionada: _categoriaInventario,
      tiendas: _tiendas,
      tiendaSeleccionada: _tiendaInventario,
      totalFiltrado: filtradas.length,
      pagina: pagina,
      totalPaginas: totalPaginas,
      tiendaSinProductos: deTienda.isEmpty,
      onBuscar: (t) => setState(() {
        _busquedaInventario = t;
        _pagina = 1;
      }),
      onCategoria: (c) => setState(() {
        _categoriaInventario = c;
        _pagina = 1;
      }),
      onTienda: (t) => setState(() {
        _tiendaInventario = t;
        _pagina = 1;
      }),
      onPagina: (p) => setState(() => _pagina = p),
      onAgregar: _agregarProducto,
      onEditar: _editarProducto,
      onReponer: _reponer,
      onEliminar: _eliminarProducto,
    );
  }

  Widget _historial() {
    final hoy = DateTime.now();
    final texto = _busquedaHistorial.trim().toLowerCase().replaceAll('#', '');

    // _ventas ya trae solo el día elegido; la tienda y la búsqueda se filtran aquí.
    final ventas = _ventas
        .where((v) => _tiendaHistorial == null || v.idTienda == _tiendaHistorial)
        .where((v) =>
            texto.isEmpty ||
            v.numero.toLowerCase().contains(texto) ||
            v.nombreCajero.toLowerCase().contains(texto))
        .toList();
    final total = ventas.fold(0, (s, v) => s + v.total);

    return HistorialVentasPage(
      ventas: ventas,
      cantidad: ventas.length,
      total: total,
      // Redondeado, no truncado: $4.860.200 / 138 = $35.219 (F-10 CA-1).
      promedio: ventas.isEmpty ? 0 : (total / ventas.length).round(),
      cargando: _cargandoHistorial,
      error: _errorHistorial,
      onReintentar: _cargarHistorial,
      tiendas: _tiendas,
      tiendaSeleccionada: _tiendaHistorial,
      diasAtras: _diasAtrasHistorial,
      opcionesDias: const [0, 1, 2, 3, 4, 5, 6],
      etiquetaDia: (d) {
        final f = DateTime(hoy.year, hoy.month, hoy.day - d);
        final fecha = '${f.day}/${f.month}/${f.year}';
        if (d == 0) return 'Hoy · $fecha';
        if (d == 1) return 'Ayer · $fecha';
        return fecha;
      },
      onBuscar: (t) => setState(() => _busquedaHistorial = t),
      onTienda: (t) => setState(() => _tiendaHistorial = t),
      onDia: (d) {
        setState(() => _diasAtrasHistorial = d);
        _cargarHistorial();
      },
    );
  }
}
