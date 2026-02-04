import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home_android/presentation/pages/home_android_page.dart';
import '../../features/registro_horario/presentation/pages/registro_horario_page.dart';
import '../../features/checklist_ambulancia/presentation/pages/checklist_ambulancia_page.dart';
import '../../features/partes_diarios/presentation/pages/partes_diarios_page.dart';
import '../../features/incidencias/presentation/pages/incidencias_page.dart';
import '../../features/perfil/presentation/pages/perfil_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../widgets/layouts/main_layout.dart';

/// Configuración del router de AmbuTrack Mobile
///
/// Define las 7 rutas principales:
/// 1. /login - Login
/// 2. / - Home Android
/// 3. /registro-horario - Fichar entrada/salida
/// 4. /checklist-ambulancia - Revisión pre-servicio
/// 5. /partes-diarios - Informes de servicio
/// 6. /incidencias - Reportar problemas
/// 7. /perfil - Mi perfil
final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: <RouteBase>[
    // Ruta pública - Login
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (BuildContext context, GoRouterState state) {
        return const LoginPage();
      },
    ),

    // Rutas protegidas - Shell con BottomNavigationBar
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child) {
        return MainLayout(child: child);
      },
      routes: <RouteBase>[
        // Home Android
        GoRoute(
          path: '/',
          name: 'home',
          builder: (BuildContext context, GoRouterState state) {
            return const HomeAndroidPage();
          },
        ),

        // Registro de Horario
        GoRoute(
          path: '/registro-horario',
          name: 'registro-horario',
          builder: (BuildContext context, GoRouterState state) {
            return const RegistroHorarioPage();
          },
        ),

        // Checklist de Ambulancia
        GoRoute(
          path: '/checklist-ambulancia',
          name: 'checklist-ambulancia',
          builder: (BuildContext context, GoRouterState state) {
            return const ChecklistAmbulanciaPage();
          },
        ),

        // Partes Diarios
        GoRoute(
          path: '/partes-diarios',
          name: 'partes-diarios',
          builder: (BuildContext context, GoRouterState state) {
            return const PartesDiariosPage();
          },
        ),

        // Incidencias
        GoRoute(
          path: '/incidencias',
          name: 'incidencias',
          builder: (BuildContext context, GoRouterState state) {
            return const IncidenciasPage();
          },
        ),

        // Perfil
        GoRoute(
          path: '/perfil',
          name: 'perfil',
          builder: (BuildContext context, GoRouterState state) {
            return const PerfilPage();
          },
        ),
      ],
    ),
  ],

  // TODO: Implementar redirect con AuthBloc cuando esté listo
  // redirect: (context, state) {
  //   final isAuthenticated = context.read<AuthBloc>().state is AuthAuthenticated;
  //   final isLoginRoute = state.matchedLocation == '/login';
  //
  //   if (!isAuthenticated && !isLoginRoute) {
  //     return '/login';
  //   }
  //   if (isAuthenticated && isLoginRoute) {
  //     return '/';
  //   }
  //   return null;
  // },

  errorBuilder: (BuildContext context, GoRouterState state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Text('Error: ${state.error?.toString()}'),
      ),
    );
  },
);
