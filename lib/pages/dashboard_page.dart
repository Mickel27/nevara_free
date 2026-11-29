import 'package:flutter/material.dart';
import '../models/resumen.dart';
import '../theme/app_colors.dart';
import '../utils/formato.dart';
import '../widgets/alerta_bajo_stock.dart';
import '../widgets/estado_error.dart';
import '../widgets/etiqueta_estado.dart';
import '../widgets/grafico_ventas_semana.dart';
import '../widgets/tarjeta_estadistica.dart';

/// Resumen de la cadena (F-04). Stateless: la Screen le pasa el [Resumen]
/// que calcula la base de datos (vistas de 08_resumen.sql) para la tienda
/// elegida, junto con el estado de carga y el error. Aquí no se suma nada.
class DashboardPage extends StatelessWidget {
  /// Cuántos productos se muestran en "Productos con poco inventario".
  static const _maximoPocoInventario = 6;

  /// Null mientras llega la primera carga.
  final Resumen? resumen;
  final bool cargando;
  final String? error;

  /// Ciudad de la tienda elegida en el selector. Null = todas las tiendas.
  final String? ciudadFiltrada;

  final VoidCallback onReintentar;
  final VoidCallback onVerInventario;

  const DashboardPage({
    super.key,
    required this.resumen,
    required this.cargando,
    required this.error,
    required this.ciudadFiltrada,
    required this.onReintentar,
    required this.onVerInventario,
  });

  @override
  Widget build(BuildContext context) {
    // F-04 CA-6: si no se pudo cargar, mensaje y opción de reintentar.
    if (error != null && !cargando) {
      return EstadoError(mensaje: error!, onReintentar: onReintentar);
    }

    final r = resumen;
    final mostrarDatos = r != null && !cargando;
    final alerta = mostrarDatos ? r.mensajeAlerta : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // El aviso solo aparece si hay productos bajos o agotados (F-04 CA-5).
          if (alerta != null) ...[
            AlertaBajoStock(mensaje: alerta),
            const SizedBox(height: 20),
          ],
          Row(
            children: [
              Expanded(
                child: TarjetaEstadistica(
                  icono: Icons.inventory_2_outlined,
                  titulo: 'Productos registrados',
                  valor: '${r?.productosRegistrados ?? 0}',
                  detalle: 'Catálogo unificado',
                  cargando: !mostrarDatos,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TarjetaEstadistica(
                  icono: Icons.warning_amber_rounded,
                  titulo: 'Productos con bajo stock',
                  valor: '${r?.productosBajoStock ?? 0}',
                  detalle: r?.detalleBajoStock ?? '',
                  alerta: (r?.productosBajoStock ?? 0) > 0,
                  cargando: !mostrarDatos,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TarjetaEstadistica(
                  icono: Icons.attach_money,
                  titulo: 'Ventas del día',
                  valor: formatearPesos(r?.ventasDelDia ?? 0),
                  detalle: '${r?.transaccionesDelDia ?? 0} transacciones',
                  cargando: !mostrarDatos,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TarjetaEstadistica(
                  icono: Icons.storefront_outlined,
                  titulo: 'Tiendas',
                  valor: ciudadFiltrada != null ? '1' : '${r?.numeroTiendas ?? 0}',
                  detalle: ciudadFiltrada ?? 'En ${r?.numeroCiudades ?? 0} ciudades',
                  cargando: !mostrarDatos,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: GraficoVentasSemana(
                  semana: r?.semana ?? const [],
                  variacion: r?.variacionSemanal,
                  cargando: !mostrarDatos,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(flex: 2, child: _pocoInventario(mostrarDatos ? r.bajoStock : null)),
            ],
          ),
        ],
      ),
    );
  }

  /// Lista "Productos con poco inventario". [filas] es null mientras carga.
  Widget _pocoInventario(List<FilaBajoStock>? filas) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Productos con poco inventario', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              TextButton(onPressed: onVerInventario, child: const Text('Ver inventario →')),
            ],
          ),
          const SizedBox(height: 8),
          if (filas == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Todos los productos tienen existencias suficientes',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            )
          else
            for (final fila in filas.take(_maximoPocoInventario)) _filaPocoInventario(fila),
        ],
      ),
    );
  }

  /// Una fila: producto y tienda a la izquierda, "existencias / mínimo" y estado a la derecha.
  Widget _filaPocoInventario(FilaBajoStock fila) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.borderSubtle))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fila.producto, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(fila.tienda, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // F-04 CA-2: un producto agotado se ve como "0 / 12".
              Text(
                '${fila.existencias} / ${fila.minimo}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Text('stock / mín.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(width: 12),
          EtiquetaEstado(estado: fila.estado),
        ],
      ),
    );
  }
}
