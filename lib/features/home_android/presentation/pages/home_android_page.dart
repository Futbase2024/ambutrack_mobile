import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stat_card.dart';

/// Página Home de AmbuTrack Mobile
///
/// Dashboard principal para personal de campo con datos reales del usuario.
class HomeAndroidPage extends StatelessWidget {
  const HomeAndroidPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            // Mostrar loading si está verificando
            if (state is AuthInitial || state is AuthLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Si no está autenticado (no debería pasar por protección de rutas)
            if (state is! AuthAuthenticated) {
              return const Center(
                child: Text('No autenticado'),
              );
            }

            final user = state.user;

            return RefreshIndicator(
              onRefresh: () async {
                // TODO: Refrescar datos del dashboard
                await Future.delayed(const Duration(seconds: 1));
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  // Header con datos del usuario
                  DashboardHeader(user: user),
                  const SizedBox(height: 24),

                  // Estado del turno
                  _buildShiftStatus(),
                  const SizedBox(height: 24),

                  // Estadísticas del día
                  const Text(
                    'Resumen del Día',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStatsGrid(),
                  const SizedBox(height: 24),

                  // Accesos rápidos
                  const Text(
                    'Accesos Rápidos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildQuickActionsGrid(context),
                  const SizedBox(height: 24),

                  // Servicios recientes
                  const Text(
                    'Servicios Recientes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRecentServices(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Estado del turno actual
  Widget _buildShiftStatus() {
    return Card(
      elevation: 2,
      color: AppColors.success.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time,
                color: AppColors.success,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Turno Mañana',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '08:00 - 16:00 • 4h 30m restantes',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'ACTIVO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Grid de estadísticas
  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: const <Widget>[
        StatCard(
          icon: Icons.local_shipping,
          label: 'Servicios Realizados',
          value: '3',
          color: AppColors.primary,
        ),
        StatCard(
          icon: Icons.schedule,
          label: 'Horas Trabajadas',
          value: '3.5',
          color: AppColors.secondary,
        ),
        StatCard(
          icon: Icons.speed,
          label: 'Kilómetros',
          value: '45',
          color: AppColors.success,
        ),
        StatCard(
          icon: Icons.check_circle,
          label: 'Checklists Completados',
          value: '2',
          color: AppColors.info,
        ),
      ],
    );
  }

  /// Grid de accesos rápidos
  Widget _buildQuickActionsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: <Widget>[
        QuickActionCard(
          icon: Icons.login,
          title: 'Fichar',
          description: 'Entrada/Salida',
          color: AppColors.primary,
          onTap: () => context.go('/registro-horario'),
        ),
        QuickActionCard(
          icon: Icons.checklist,
          title: 'Checklist',
          description: 'Revisión Vehículo',
          color: AppColors.secondary,
          onTap: () => context.go('/checklist-ambulancia'),
        ),
        QuickActionCard(
          icon: Icons.warning_amber,
          title: 'Incidencias',
          description: 'Reportar Problema',
          color: AppColors.warning,
          onTap: () => context.go('/incidencias'),
        ),
        QuickActionCard(
          icon: Icons.assignment,
          title: 'Partes',
          description: 'Ver Informes',
          color: AppColors.info,
          onTap: () => context.go('/partes-diarios'),
        ),
      ],
    );
  }

  /// Lista de servicios recientes
  Widget _buildRecentServices() {
    // TODO: Conectar con datos reales de Supabase
    final servicios = [
      {
        'id': 'SRV-001',
        'tipo': 'Urgencia',
        'origen': 'Hospital Central',
        'destino': 'Clínica Norte',
        'hora': '09:15',
        'estado': 'completado',
      },
      {
        'id': 'SRV-002',
        'tipo': 'Traslado',
        'origen': 'Residencia San José',
        'destino': 'Hospital General',
        'hora': '11:30',
        'estado': 'completado',
      },
      {
        'id': 'SRV-003',
        'tipo': 'Programado',
        'origen': 'Centro de Salud',
        'destino': 'Hospital Central',
        'hora': '14:00',
        'estado': 'pendiente',
      },
    ];

    return Card(
      elevation: 2,
      child: Column(
        children: servicios.map((servicio) {
          final isCompleted = servicio['estado'] == 'completado';
          final statusColor = isCompleted ? AppColors.success : AppColors.warning;
          final statusText = isCompleted ? 'COMPLETADO' : 'PENDIENTE';

          return ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.schedule,
                color: statusColor,
              ),
            ),
            title: Text(
              '${servicio['id']} - ${servicio['tipo']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 4),
                Text('🏥 ${servicio['origen']} → ${servicio['destino']}'),
                const SizedBox(height: 2),
                Text(
                  '🕐 ${servicio['hora']}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
            onTap: () {
              // TODO: Navegar a detalle del servicio
            },
          );
        }).toList(),
      ),
    );
  }
}
