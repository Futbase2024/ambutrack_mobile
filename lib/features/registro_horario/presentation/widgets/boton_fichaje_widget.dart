import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/registro_horario_state.dart';

/// Widget del botón principal de fichaje
class BotonFichajeWidget extends StatefulWidget {
  const BotonFichajeWidget({
    super.key,
    required this.estadoActual,
    required this.onFichar,
  });

  final EstadoFichaje estadoActual;
  final Function(double lat, double lon, double precision, String? observaciones) onFichar;

  @override
  State<BotonFichajeWidget> createState() => _BotonFichajeWidgetState();
}

class _BotonFichajeWidgetState extends State<BotonFichajeWidget> {
  Position? _currentPosition;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacion();
  }

  Future<void> _obtenerUbicacion() async {
    setState(() => _isLoadingLocation = true);

    try {
      // Verificar permisos
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Se necesitan permisos de ubicación para fichar'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() => _isLoadingLocation = false);
        return;
      }

      // Obtener ubicación actual
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al obtener ubicación: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      setState(() => _isLoadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esFicharEntrada = widget.estadoActual == EstadoFichaje.fuera;
    final color = esFicharEntrada ? AppColors.success : AppColors.error;
    final icono = esFicharEntrada ? Icons.login : Icons.logout;
    final texto = esFicharEntrada ? 'FICHAR ENTRADA' : 'FICHAR SALIDA';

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
            // Botón de fichaje
            InkWell(
              onTap: _currentPosition != null && !_isLoadingLocation
                  ? () => _mostrarDialogoObservaciones(context)
                  : null,
              borderRadius: BorderRadius.circular(100),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: _currentPosition != null && !_isLoadingLocation
                      ? color
                      : Colors.grey[400],
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoadingLocation)
                      const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    else
                      Icon(
                        icono,
                        size: 64,
                        color: Colors.white,
                      ),
                    const SizedBox(height: 12),
                    Text(
                      _isLoadingLocation ? 'UBICANDO...' : texto,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Información de GPS
            if (_currentPosition != null) ...[
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.gps_fixed,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'GPS: ${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Precisión: ${_currentPosition!.accuracy.toStringAsFixed(1)}m',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
            ] else if (!_isLoadingLocation) ...[
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.gps_off,
                    size: 16,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Sin ubicación GPS',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _obtenerUbicacion,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _mostrarDialogoObservaciones(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(widget.estadoActual == EstadoFichaje.fuera
            ? 'Fichar Entrada'
            : 'Fichar Salida'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Observaciones (opcional)',
            hintText: 'Ej: Llegué tarde por tráfico',
          ),
          maxLines: 3,
          maxLength: 200,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              widget.onFichar(
                _currentPosition!.latitude,
                _currentPosition!.longitude,
                _currentPosition!.accuracy,
                controller.text.trim().isEmpty ? null : controller.text.trim(),
              );
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}
