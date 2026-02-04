import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Localizador de servicios global usando GetIt
final GetIt getIt = GetIt.instance;

/// Configuración de la inyección de dependencias
///
/// Registra todas las dependencias manualmente por ahora.
/// TODO: Migrar a injectable cuando build_runner funcione correctamente.
Future<void> configureDependencies() async {
  // Registro de SupabaseClient
  getIt.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // TODO: Agregar más dependencias aquí cuando se necesiten
}
