import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/checklist_ambulancia/presentation/pages/checklist_ambulancia_page.dart';
import '../../features/home_android/presentation/pages/home_android_page.dart';
import '../../features/incidencias/presentation/pages/incidencias_page.dart';
import '../../features/partes_diarios/presentation/pages/partes_diarios_page.dart';
import '../../features/perfil/presentation/pages/perfil_page.dart';
import '../../features/registro_horario/presentation/pages/registro_horario_page.dart';
import '../widgets/layouts/main_layout.dart';

/// Configuración del router de AmbuTrack Mobile
///
/// Define las 7 rutas principales con protección de autenticación:
/// 1. /login - Login (pública)
/// 2. / - Home Android (protegida)
/// 3. /registro-horario - Fichar entrada/salida (protegida)
/// 4. /checklist-ambulancia - Revisión pre-servicio (protegida)
/// 5. /partes-diarios - Informes de servicio (protegida)
/// 6. /incidencias - Reportar problemas (protegida)
/// 7. /perfil - Mi perfil (protegida)
GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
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

    // Protección de rutas basada en AuthBloc
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authBloc.state;
      final isAuthenticated = authState is AuthAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login';

      // Si no está autenticado y no está en login, redirigir a login
      if (!isAuthenticated && !isLoginRoute) {
        debugPrint('🔒 [Router] Ruta protegida, redirigiendo a /login');
        return '/login';
      }

      // Si está autenticado y está en login, redirigir al home
      if (isAuthenticated && isLoginRoute) {
        debugPrint('✅ [Router] Ya autenticado, redirigiendo a /');
        return '/';
      }

      // No redirigir
      return null;
    },

    // Escuchar cambios del AuthBloc para refrescar rutas
    refreshListenable: GoRouterRefreshStream(authBloc.stream),

    errorBuilder: (BuildContext context, GoRouterState state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text('Error: ${state.error?.toString()}'),
        ),
      );
    },
  );
}

/// Helper para convertir un Stream en un Listenable
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
