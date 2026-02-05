import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/datasources/registros_horarios/registros_horarios_datasource.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/registro_horario_state.dart';

/// Widget que muestra el estado actual del fichaje (Dentro/Fuera)
class EstadoActualWidget extends StatelessWidget {
  const EstadoActualWidget({
    super.key,
    required this.estadoActual,
    this.ultimoRegistro,
  });

  final EstadoFichaje estadoActual;
  final RegistroHorarioEntity? ultimoRegistro;

  @override
  Widget build(BuildContext context) {
    final estaAdentro = estadoActual == EstadoFichaje.dentro;
    final color = estaAdentro ? AppColors.success : AppColors.gray400;
    final icono = estaAdentro ? Icons.check_circle : Icons.remove_circle;
    final texto = estaAdentro ? 'DENTRO' : 'FUERA';

    return Card(
      elevation: 2,
      color: Colors.grey[100],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Título
            Text(
              'Estado Actual',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),

            // Icono y Estado
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icono,
                  color: color,
                  size: 48,
                ),
                const SizedBox(width: 12),
                Text(
                  texto,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: color,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Información del último fichaje
            if (ultimoRegistro != null) ...[
              const Divider(),
              const SizedBox(height: 8),
              _buildUltimoFichajeInfo(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUltimoFichajeInfo(BuildContext context) {
    if (ultimoRegistro == null) return const SizedBox.shrink();

    final tipo = ultimoRegistro!.tipoFichaje == TipoFichaje.entrada
        ? 'Entrada'
        : 'Salida';
    final fecha = DateFormat('dd/MM/yyyy').format(ultimoRegistro!.fechaHora);
    final hora = DateFormat('HH:mm').format(ultimoRegistro!.fechaHora);

    // Calcular duración de la jornada si está dentro
    String? duracion;
    if (estadoActual == EstadoFichaje.dentro) {
      final diff = DateTime.now().difference(ultimoRegistro!.fechaHora);
      final horas = diff.inHours;
      final minutos = diff.inMinutes.remainder(60);
      duracion = '${horas}h ${minutos}m';
    }

    return Column(
      children: [
        Text(
          'Último fichaje: $tipo',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$fecha a las $hora',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        if (duracion != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Jornada: $duracion',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
