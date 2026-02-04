import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Página de Registro de Horario
///
/// Permite fichar entrada/salida y pausas
class RegistroHorarioPage extends StatelessWidget {
  const RegistroHorarioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Horario'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.schedule,
                size: 100,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Registro de Horario',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Feature en desarrollo',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Implementar fichaje
                },
                icon: const Icon(Icons.login),
                label: const Text('Fichar Entrada'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
