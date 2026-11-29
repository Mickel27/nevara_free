import 'package:flutter/material.dart';
import '../models/resumen.dart';
import '../theme/app_colors.dart';

/// Barras de ventas por día (en millones), con la de hoy resaltada (F-04).
/// Recibe los 7 días del [Resumen] ya sumados por la base de datos.
/// Se dibuja con Container: no usa paquetes externos.
class GraficoVentasSemana extends StatelessWidget {
  static const _diasCortos = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _altoMaximo = 150.0;

  /// Los últimos 7 días, del más antiguo a hoy.
  final List<VentaDelDia> semana;

  /// Por ejemplo "+8,4% vs. semana anterior". Null = no se muestra.
  final String? variacion;

  /// Mientras carga el resumen se muestra un indicador en lugar de las barras.
  final bool cargando;

  const GraficoVentasSemana({
    super.key,
    required this.semana,
    this.variacion,
    this.cargando = false,
  });

  /// "Hoy" para el último día; si no, el nombre corto del día de la semana.
  String _etiqueta(int i) =>
      i == semana.length - 1 ? 'Hoy' : _diasCortos[semana[i].dia.weekday - 1];

  @override
  Widget build(BuildContext context) {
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ventas de la semana', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('Millones de pesos', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (variacion != null && !cargando)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.toastBg, borderRadius: BorderRadius.circular(16)),
                  child: Text(
                    variacion!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (cargando)
            const SizedBox(
              height: _altoMaximo + 40,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            _barras(),
        ],
      ),
    );
  }

  Widget _barras() {
    final valores = [for (final v in semana) v.total / 1000000];
    final maximo = valores.isEmpty ? 0.0 : valores.reduce((a, b) => a > b ? a : b);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < valores.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    valores[i].toStringAsFixed(1).replaceAll('.', ','),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: i == valores.length - 1 ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    // Un día sin ventas se ve como una barra mínima de 4 px.
                    height: maximo == 0 ? 4.0 : (valores[i] / maximo * _altoMaximo).clamp(4.0, _altoMaximo).toDouble(),
                    decoration: BoxDecoration(
                      color: i == valores.length - 1 ? AppColors.primary : const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _etiqueta(i),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: i == valores.length - 1 ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
