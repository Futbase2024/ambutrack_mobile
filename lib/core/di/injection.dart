import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

/// Localizador de servicios global usando GetIt
final GetIt getIt = GetIt.instance;

/// Configuración de la inyección de dependencias
///
/// Registra todas las dependencias manualmente.
Future<void> configureDependencies() async {
  // ===== CORE =====

  // Registro de SupabaseClient
  getIt.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // ===== AUTH =====

  // Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(),
  );

  // BLoC (Singleton para mantener el estado global de autenticación)
  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(authRepository: getIt<AuthRepository>()),
  );
}
