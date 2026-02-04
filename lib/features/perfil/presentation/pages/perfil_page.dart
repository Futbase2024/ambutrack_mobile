import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';

/// Página de Perfil de Usuario
///
/// Muestra información del usuario y opciones de configuración
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // Avatar y nombre
          Center(
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary,
                  child: const Text(
                    'UP',
                    style: TextStyle(fontSize: 32, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Usuario de Prueba',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'usuario@ambutrack.com',
                  style: TextStyle(color: AppColors.textSecondaryLight),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Opciones
          Card(
            child: Column(
              children: <Widget>[
                _buildOption(
                  icon: Icons.badge,
                  title: 'Información Personal',
                  onTap: () {
                    // TODO: Ver información personal
                  },
                ),
                const Divider(height: 1),
                _buildOption(
                  icon: Icons.schedule,
                  title: 'Mis Horarios',
                  onTap: () {
                    // TODO: Ver horarios
                  },
                ),
                const Divider(height: 1),
                _buildOption(
                  icon: Icons.history,
                  title: 'Historial de Servicios',
                  onTap: () {
                    // TODO: Ver historial
                  },
                ),
                const Divider(height: 1),
                _buildOption(
                  icon: Icons.settings,
                  title: 'Configuración',
                  onTap: () {
                    // TODO: Abrir configuración
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cerrar sesión
          Card(
            child: _buildOption(
              icon: Icons.logout,
              title: 'Cerrar Sesión',
              textColor: AppColors.error,
              onTap: () {
                // TODO: Implementar logout con Supabase
                context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor),
      title: Text(
        title,
        style: TextStyle(color: textColor),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
