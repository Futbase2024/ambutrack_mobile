import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/traslados_repository.dart';
import 'traslados_event.dart';
import 'traslados_state.dart';

/// BLoC para gestionar el estado de los traslados
class TrasladosBloc extends Bloc<TrasladosEvent, TrasladosState> {
  TrasladosBloc(this._repository) : super(const TrasladosInitial()) {
    on<CargarTrasladosActivos>(_onCargarTrasladosActivos);
    on<CargarTraslado>(_onCargarTraslado);
    on<CambiarEstadoTraslado>(_onCambiarEstadoTraslado);
    on<IniciarStreamTrasladosActivos>(_onIniciarStreamTrasladosActivos);
    on<TrasladosStreamActualizado>(_onTrasladosStreamActualizado);
    on<CargarHistorialEstados>(_onCargarHistorialEstados);
    on<RefrescarTraslados>(_onRefrescarTraslados);
  }

  final TrasladosRepository _repository;
  StreamSubscription? _trasladosStreamSubscription;

  /// Carga los traslados activos del conductor
  Future<void> _onCargarTrasladosActivos(
    CargarTrasladosActivos event,
    Emitter<TrasladosState> emit,
  ) async {
    try {
      debugPrint('🎯 [TrasladosBloc] Cargando traslados activos del conductor: ${event.idConductor}');
      emit(const TrasladosLoading());

      final traslados = await _repository.getActivosByIdConductor(event.idConductor);

      debugPrint('✅ [TrasladosBloc] Traslados cargados: ${traslados.length}');
      emit(TrasladosLoaded(traslados: traslados));
    } catch (e, stackTrace) {
      debugPrint('❌ [TrasladosBloc] Error al cargar traslados: $e');
      debugPrint('Stack trace: $stackTrace');
      emit(TrasladosError('Error al cargar traslados: $e'));
    }
  }

  /// Carga un traslado específico
  Future<void> _onCargarTraslado(
    CargarTraslado event,
    Emitter<TrasladosState> emit,
  ) async {
    try {
      debugPrint('🎯 [TrasladosBloc] Cargando traslado: ${event.id}');

      final traslado = await _repository.getById(event.id);

      if (state is TrasladosLoaded) {
        final currentState = state as TrasladosLoaded;
        emit(currentState.copyWith(trasladoSeleccionado: traslado));
      } else {
        emit(TrasladosLoaded(
          traslados: [traslado],
          trasladoSeleccionado: traslado,
        ));
      }

      debugPrint('✅ [TrasladosBloc] Traslado cargado');
    } catch (e, stackTrace) {
      debugPrint('❌ [TrasladosBloc] Error al cargar traslado: $e');
      debugPrint('Stack trace: $stackTrace');
      emit(TrasladosError('Error al cargar traslado: $e'));
    }
  }

  /// Cambia el estado de un traslado
  Future<void> _onCambiarEstadoTraslado(
    CambiarEstadoTraslado event,
    Emitter<TrasladosState> emit,
  ) async {
    try {
      debugPrint('🎯 [TrasladosBloc] Cambiando estado del traslado ${event.idTraslado} a ${event.nuevoEstado.value}');

      // Obtener traslado actual para guardar el estado anterior
      final trasladoActual = await _repository.getById(event.idTraslado);
      final estadoAnterior = trasladoActual.estado;

      // Emitir estado de carga
      emit(CambiandoEstadoTraslado(
        idTraslado: event.idTraslado,
        estadoActual: estadoAnterior,
        estadoNuevo: event.nuevoEstado,
      ));

      // Cambiar estado en el repositorio
      final trasladoActualizado = await _repository.cambiarEstado(
        idTraslado: event.idTraslado,
        nuevoEstado: event.nuevoEstado,
        idUsuario: event.idUsuario,
        ubicacion: event.ubicacion,
        observaciones: event.observaciones,
      );

      debugPrint('✅ [TrasladosBloc] Estado cambiado exitosamente');

      // Emitir estado de éxito
      emit(EstadoCambiadoSuccess(
        traslado: trasladoActualizado,
        estadoAnterior: estadoAnterior,
      ));

      // Recargar traslados si estaban cargados
      if (state is TrasladosLoaded) {
        final currentState = state as TrasladosLoaded;
        final trasladosActualizados = currentState.traslados.map((t) {
          return t.id == trasladoActualizado.id ? trasladoActualizado : t;
        }).toList();

        emit(currentState.copyWith(
          traslados: trasladosActualizados,
          trasladoSeleccionado: trasladoActualizado,
        ));
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [TrasladosBloc] Error al cambiar estado: $e');
      debugPrint('Stack trace: $stackTrace');
      emit(TrasladosError('Error al cambiar estado: $e'));
    }
  }

  /// Inicia el stream de traslados activos en tiempo real
  Future<void> _onIniciarStreamTrasladosActivos(
    IniciarStreamTrasladosActivos event,
    Emitter<TrasladosState> emit,
  ) async {
    try {
      debugPrint('📡 [TrasladosBloc] Iniciando stream de traslados activos');

      // Cancelar subscription anterior si existe
      await _trasladosStreamSubscription?.cancel();

      // Iniciar nuevo stream
      _trasladosStreamSubscription = _repository
          .watchActivosByIdConductor(event.idConductor)
          .listen(
            (traslados) {
              debugPrint('📡 [TrasladosBloc] Stream actualizado: ${traslados.length} traslados');
              add(TrasladosStreamActualizado(traslados));
            },
            onError: (error) {
              debugPrint('❌ [TrasladosBloc] Error en stream: $error');
              add(const RefrescarTraslados());
            },
          );

      debugPrint('✅ [TrasladosBloc] Stream iniciado');
    } catch (e, stackTrace) {
      debugPrint('❌ [TrasladosBloc] Error al iniciar stream: $e');
      debugPrint('Stack trace: $stackTrace');
      emit(TrasladosError('Error al iniciar actualizaciones en tiempo real: $e'));
    }
  }

  /// Maneja las actualizaciones del stream
  Future<void> _onTrasladosStreamActualizado(
    TrasladosStreamActualizado event,
    Emitter<TrasladosState> emit,
  ) async {
    try {
      debugPrint('🔄 [TrasladosBloc] Actualizando desde stream');

      if (state is TrasladosLoaded) {
        final currentState = state as TrasladosLoaded;

        // Mantener el traslado seleccionado actualizado si existe
        final trasladoSeleccionado = currentState.trasladoSeleccionado != null
            ? event.traslados.firstWhere(
                (t) => t.id == currentState.trasladoSeleccionado!.id,
                orElse: () => currentState.trasladoSeleccionado!,
              )
            : null;

        emit(currentState.copyWith(
          traslados: event.traslados,
          trasladoSeleccionado: trasladoSeleccionado,
        ));
      } else {
        emit(TrasladosLoaded(traslados: event.traslados));
      }

      debugPrint('✅ [TrasladosBloc] Estado actualizado desde stream');
    } catch (e) {
      debugPrint('❌ [TrasladosBloc] Error al procesar actualización: $e');
    }
  }

  /// Carga el historial de estados de un traslado
  Future<void> _onCargarHistorialEstados(
    CargarHistorialEstados event,
    Emitter<TrasladosState> emit,
  ) async {
    try {
      debugPrint('🎯 [TrasladosBloc] Cargando historial de estados del traslado: ${event.idTraslado}');

      if (state is! TrasladosLoaded) {
        debugPrint('⚠️  [TrasladosBloc] No se puede cargar historial sin traslados cargados');
        return;
      }

      final historial = await _repository.getHistorialEstados(event.idTraslado);

      final currentState = state as TrasladosLoaded;
      emit(currentState.copyWith(historialEstados: historial));

      debugPrint('✅ [TrasladosBloc] Historial cargado: ${historial.length} cambios');
    } catch (e, stackTrace) {
      debugPrint('❌ [TrasladosBloc] Error al cargar historial: $e');
      debugPrint('Stack trace: $stackTrace');
      emit(TrasladosError('Error al cargar historial: $e'));
    }
  }

  /// Refresca los traslados manualmente
  Future<void> _onRefrescarTraslados(
    RefrescarTraslados event,
    Emitter<TrasladosState> emit,
  ) async {
    debugPrint('🔄 [TrasladosBloc] Refrescando traslados...');
    // El stream se encargará de actualizar automáticamente
    // Este evento es principalmente para manejar errores del stream
  }

  @override
  Future<void> close() {
    debugPrint('🔌 [TrasladosBloc] Cerrando BLoC y cancelando streams');
    _trasladosStreamSubscription?.cancel();
    return super.close();
  }
}
