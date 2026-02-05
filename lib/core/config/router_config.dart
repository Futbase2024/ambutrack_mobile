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
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const LoginPage(),
          );
        },
      ),

      // Home Android (con MainLayout)
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: MainLayout(
              child: const HomeAndroidPage(),
              isHomePage: true,
              currentLocation: '/',
            ),
          );
        },
      ),

      // Registro de Horario (página independiente con su propio AppBar)
      GoRoute(
        path: '/registro-horario',
        name: 'registro-horario',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const RegistroHorarioPage(),
          );
        },
      ),

      // Checklist de Ambulancia
      GoRoute(
        path: '/checklist-ambulancia',
        name: 'checklist-ambulancia',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const ChecklistAmbulanciaPage(),
          );
        },
      ),

      // Partes Diarios
      GoRoute(
        path: '/partes-diarios',
        name: 'partes-diarios',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const PartesDiariosPage(),
          );
        },
      ),

      // Incidencias
      GoRoute(
        path: '/incidencias',
        name: 'incidencias',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const IncidenciasPage(),
          );
        },
      ),

      // Perfil
      GoRoute(
        path: '/perfil',
        name: 'perfil',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const PerfilPage(),
          );
        },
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

/// Construye una página con transición suave
CustomTransitionPage<void> _buildPageWithTransition({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Transición de slide lateral desde la derecha con curva suave
      const begin = Offset(0.25, 0);
      const end = Offset.zero;

      final slideTween = Tween(begin: begin, end: end).chain(
        CurveTween(curve: Curves.easeOutCubic),
      );

      final fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
        CurveTween(curve: Curves.easeIn),
      );

      return FadeTransition(
        opacity: animation.drive(fadeTween),
        child: SlideTransition(
          position: animation.drive(slideTween),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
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
