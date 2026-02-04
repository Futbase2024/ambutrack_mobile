import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Página Home de AmbuTrack Mobile
///
/// Dashboard principal para personal de campo
class HomeAndroidPage extends StatelessWidget {
  const HomeAndroidPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AmbuTrack Mobile'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // TODO: Abrir notificaciones
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // Bienvenida
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Bienvenido/a',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Usuario de Prueba'),
                  Text('Conductor - Turno Mañana'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Servicios del día
          _buildSection(
            title: 'Servicios del Día',
            icon: Icons.event,
            color: AppColors.primary,
            children: <Widget>[
              _buildListTile('Servicio 001', 'Programado - 08:00'),
              _buildListTile('Servicio 002', 'En curso - 10:30'),
              _buildListTile('Servicio 003', 'Pendiente - 14:00'),
            ],
          ),
          const SizedBox(height: 16),

          // Accesos rápidos
          _buildSection(
            title: 'Accesos Rápidos',
            icon: Icons.dashboard,
            color: AppColors.secondary,
            children: <Widget>[
              _buildActionTile('Fichar', Icons.schedule),
              _buildActionTile('Checklist', Icons.checklist),
              _buildActionTile('Reportar Incidencia', Icons.warning),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        children: <Widget>[
          ListTile(
            leading: Icon(icon, color: color),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildListTile(String title, String subtitle) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        // TODO: Navegar a detalle
      },
    );
  }

  Widget _buildActionTile(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        // TODO: Acción rápida
      },
    );
  }
}
