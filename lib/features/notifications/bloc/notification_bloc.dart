// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_bloc.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Notifications BLoC with polling (RF-023).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/notification_model.dart';
import '../data/notification_repository.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/extension_minutes.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

// ── Existing events (unchanged) ─────────────────────────────────────────────

class CargarNotificaciones extends NotificationEvent {}

class NotificacionRecibida extends NotificationEvent {
  final NotificationModel notificacion;
  const NotificacionRecibida({required this.notificacion});
  @override
  List<Object?> get props => [notificacion];
}

/// Original alias kept for backward compatibility with existing screens.
class MarcarComoLeida extends NotificationEvent {
  final String idNotificacion;
  const MarcarComoLeida({required this.idNotificacion});
  @override
  List<Object?> get props => [idNotificacion];
}

class LimpiarNotificaciones extends NotificationEvent {}

// ── New events ───────────────────────────────────────────────────────────────

/// Starts periodic polling (calls the API every [intervalo]).
class IniciarPollingNotificaciones extends NotificationEvent {
  final Duration intervalo;
  const IniciarPollingNotificaciones({
    this.intervalo = const Duration(seconds: 15),
  });
  @override
  List<Object?> get props => [intervalo];
}

/// Stops polling (e.g. on logout).
class DetenerPollingNotificaciones extends NotificationEvent {}

/// Same as [MarcarComoLeida] but also persists on the backend.
class MarcarNotificacionLeida extends NotificationEvent {
  final String idNotificacion;
  const MarcarNotificacionLeida({required this.idNotificacion});
  @override
  List<Object?> get props => [idNotificacion];
}

/// Marks all notifications as read on backend and local state.
class MarcarTodasLeidas extends NotificationEvent {}

class EliminarNotificacion extends NotificationEvent {
  final String idNotificacion;
  const EliminarNotificacion({required this.idNotificacion});
  @override
  List<Object?> get props => [idNotificacion];
}

class EliminarTodasNotificaciones extends NotificationEvent {}

/// Host authorizes QR extension for request [idSolicitud].
class AutorizarExtensionQr extends NotificationEvent {
  final int idSolicitud;
  final int minutosExtra;
  const AutorizarExtensionQr({
    required this.idSolicitud,
    this.minutosExtra = kMinutosExtensionDefecto,
  });
  @override
  List<Object?> get props => [idSolicitud, minutosExtra];
}

/// Host denies QR extension requested by guard.
class DenegarExtensionQr extends NotificationEvent {
  final int idSolicitud;
  const DenegarExtensionQr({required this.idSolicitud});
  @override
  List<Object?> get props => [idSolicitud];
}

/// Internal timer event — do not use from the UI.
class _TickPolling extends NotificationEvent {}

// ── States ───────────────────────────────────────────────────────────────────

abstract class NotificationState extends Equatable {
  const NotificationState();
  @override
  List<Object?> get props => [];
}

// ── Existing states (unchanged) ─────────────────────────────────────────────

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificacionesLoaded extends NotificationState {
  final List<NotificationModel> notificaciones;
  final int noLeidas;

  const NotificacionesLoaded({
    required this.notificaciones,
    required this.noLeidas,
  });

  @override
  List<Object?> get props => [notificaciones, noLeidas];
}

class NotificationError extends NotificationState {
  final String mensaje;
  const NotificationError({required this.mensaje});
  @override
  List<Object?> get props => [mensaje];
}

// ── New states ───────────────────────────────────────────────────────────────

/// Emitted when polling detects a new notification of type
/// [visitante_ingreso], [solicitud_extension] o [qr_expirado_tolerancia].
class NuevaNotificacionRecibida extends NotificationState {
  final NotificationModel notificacion;
  final List<NotificationModel> todasLasNotificaciones;
  final int noLeidas;

  const NuevaNotificacionRecibida({
    required this.notificacion,
    required this.todasLasNotificaciones,
    required this.noLeidas,
  });

  bool get esIngreso =>
      notificacion.tipo == TipoNotificacion.visitanteIngreso;

  bool get esSolicitudExtension =>
      notificacion.tipo == TipoNotificacion.solicitudExtension ||
          notificacion.tipo == TipoNotificacion.qrExpiradoTolerancia;

  @override
  List<Object?> get props => [notificacion, todasLasNotificaciones, noLeidas];
}

/// Result of [AutorizarExtensionQr] or [DenegarExtensionQr].
class ExtensionQrResultado extends NotificationState {
  final bool exito;
  final String mensaje;
  const ExtensionQrResultado({required this.exito, required this.mensaje});
  @override
  List<Object?> get props => [exito, mensaje];
}

/// Emitted while authorize/deny extension API call is in flight.
class ExtensionQrProcesando extends NotificationState {
  const ExtensionQrProcesando();
}

// ── Bloc ──────────────────────────────────────────────────────────────────────

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  static const String _modulo = 'NOTIFICATION_BLOC';

  final NotificationRepository _repository;

  /// In-memory local state (same as v1).
  final List<NotificationModel> _notificaciones = [];

  /// Already processed IDs — avoids treating existing notifications as new.
  final Set<String> _idsVistos = {};

  Timer? _pollingTimer;

  NotificationBloc({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository(),
        super(NotificationInitial()) {
    // ── Handlers que ya existían ──────────────────────────────────────────
    on<CargarNotificaciones>(_onCargarNotificaciones);
    on<NotificacionRecibida>(_onNotificacionRecibida);
    on<MarcarComoLeida>(_onMarcarComoLeida);
    on<LimpiarNotificaciones>(_onLimpiar);

    // ── Handlers nuevos ───────────────────────────────────────────────────
    on<IniciarPollingNotificaciones>(_onIniciarPolling);
    on<DetenerPollingNotificaciones>(_onDetenerPolling);
    on<_TickPolling>(_onTick);
    on<MarcarNotificacionLeida>(_onMarcarNotificacionLeida);
    on<MarcarTodasLeidas>(_onMarcarTodasLeidas);
    on<EliminarNotificacion>(_onEliminarNotificacion);
    on<EliminarTodasNotificaciones>(_onEliminarTodas);
    on<AutorizarExtensionQr>(_onAutorizarExtension);
    on<DenegarExtensionQr>(_onDenegarExtension);
  }

  // =========================================================================
  // Handlers que ya existían — lógica original preservada
  // =========================================================================

  Future<void> _onCargarNotificaciones(
      CargarNotificaciones event,
      Emitter<NotificationState> emit,
      ) async {
    emit(NotificationLoading());

    try {
      final notificaciones = await _repository.obtenerTodas();

      _notificaciones
        ..clear()
        ..addAll(notificaciones);

      // Registrar todos los IDs para que el polling no los trate como nuevos
      for (final n in notificaciones) {
        _idsVistos.add(n.id);
      }

      AppLogger.info(
        _modulo,
        'Notificaciones reales cargadas: ${_notificaciones.length}',
      );

      emit(NotificacionesLoaded(
        notificaciones: List.from(_notificaciones),
        noLeidas: _notificaciones.where((n) => !n.leida).length,
      ));
    } on AppException catch (e) {
      emit(NotificationError(mensaje: e.mensaje));
    } catch (e) {
      AppLogger.error(_modulo, 'Error al cargar notificaciones: $e');
      emit(const NotificationError(
        mensaje: 'No fue posible obtener las notificaciones. Intente nuevamente',
      ));
    }
  }

  void _onNotificacionRecibida(
      NotificacionRecibida event,
      Emitter<NotificationState> emit,
      ) {
    AppLogger.info(
      _modulo,
      'Nueva notificación recibida localmente: ${event.notificacion.tipo}',
    );

    _notificaciones.insert(0, event.notificacion);
    _idsVistos.add(event.notificacion.id);

    emit(NotificacionesLoaded(
      notificaciones: List.from(_notificaciones),
      noLeidas: _notificaciones.where((n) => !n.leida).length,
    ));
  }

  void _onMarcarComoLeida(
      MarcarComoLeida event,
      Emitter<NotificationState> emit,
      ) {
    final index = _notificaciones.indexWhere(
          (n) => n.id == event.idNotificacion,
    );

    if (index != -1) {
      _notificaciones[index] =
          _notificaciones[index].copyWith(leida: true);

      emit(NotificacionesLoaded(
        notificaciones: List.from(_notificaciones),
        noLeidas: _notificaciones.where((n) => !n.leida).length,
      ));
    }
  }

  void _onLimpiar(
      LimpiarNotificaciones event,
      Emitter<NotificationState> emit,
      ) {
    _notificaciones.clear();
    _idsVistos.clear();
    _pollingTimer?.cancel();
    emit(NotificationInitial());
  }

  // =========================================================================
  // Handlers nuevos
  // =========================================================================

  Future<void> _onIniciarPolling(
      IniciarPollingNotificaciones event,
      Emitter<NotificationState> emit,
      ) async {
    _pollingTimer?.cancel();

    // Primera carga inmediata sin emitir Loading (no interrumpe la UI)
    await _fetchYClasificar(emit);

    _pollingTimer = Timer.periodic(event.intervalo, (_) {
      if (!isClosed) add(_TickPolling());
    });

    AppLogger.info(
        _modulo, 'Polling iniciado cada ${event.intervalo.inSeconds}s');
  }

  Future<void> _onDetenerPolling(
      DetenerPollingNotificaciones event,
      Emitter<NotificationState> emit,
      ) async {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    AppLogger.info(_modulo, 'Polling detenido');
  }

  Future<void> _onTick(
      _TickPolling event,
      Emitter<NotificationState> emit,
      ) async {
    await _fetchYClasificar(emit);
  }

  Future<void> _onMarcarNotificacionLeida(
      MarcarNotificacionLeida event,
      Emitter<NotificationState> emit,
      ) async {
    if (event.idNotificacion.trim().isEmpty) {
      AppLogger.warning(_modulo, 'Marcar leída: id de notificación vacío');
      return;
    }

    final index = _notificaciones.indexWhere(
          (n) => n.id == event.idNotificacion,
    );
    if (index == -1) return;

    final anterior = _notificaciones[index];
    _notificaciones[index] = anterior.copyWith(leida: true);
    _emitirListaActual(emit);

    try {
      await _repository.marcarLeida(event.idNotificacion);
    } catch (e) {
      AppLogger.error(_modulo, 'Error al marcar leída en backend: $e');
      _notificaciones[index] = anterior;
      _emitirListaActual(emit);
    }
  }

  Future<void> _onMarcarTodasLeidas(
      MarcarTodasLeidas event,
      Emitter<NotificationState> emit,
      ) async {
    for (int i = 0; i < _notificaciones.length; i++) {
      _notificaciones[i] = _notificaciones[i].copyWith(leida: true);
    }
    _emitirListaActual(emit);

    try {
      await _repository.marcarTodasLeidas();
    } catch (e) {
      AppLogger.error(_modulo, 'Error al marcar todas en backend: $e');
    }
  }

  Future<void> _onEliminarNotificacion(
      EliminarNotificacion event,
      Emitter<NotificationState> emit,
      ) async {
    _notificaciones.removeWhere((n) => n.id == event.idNotificacion);
    _idsVistos.remove(event.idNotificacion);
    _emitirListaActual(emit);

    try {
      await _repository.eliminar(event.idNotificacion);
    } catch (e) {
      AppLogger.error(_modulo, 'Error al eliminar notificación: $e');
    }
  }

  Future<void> _onEliminarTodas(
      EliminarTodasNotificaciones event,
      Emitter<NotificationState> emit,
      ) async {
    _notificaciones.clear();
    _idsVistos.clear();
    _emitirListaActual(emit);

    try {
      await _repository.eliminarTodas();
    } catch (e) {
      AppLogger.error(_modulo, 'Error al eliminar todas: $e');
    }
  }

  Future<void> _onAutorizarExtension(
      AutorizarExtensionQr event,
      Emitter<NotificationState> emit,
      ) async {
    emit(const ExtensionQrProcesando());
    try {
      await _repository.extenderQr(
        event.idSolicitud,
        minutosExtra: event.minutosExtra,
      );
      AppLogger.info(
          _modulo, 'QR extendido — id_solicitud: ${event.idSolicitud}');
      emit(ExtensionQrResultado(
        exito: true,
        mensaje:
            'Tiempo extendido ${_minutosLabel(event.minutosExtra)}. '
            'El vigilante ya puede registrar el ingreso. '
            'El visitante recibirá un correo.',
      ));
    } catch (e) {
      AppLogger.error(_modulo, 'Error al extender QR: $e');
      emit(const ExtensionQrResultado(
        exito: false,
        mensaje: AppStrings.errorExtensionAnfitrion,
      ));
    }
    _emitirListaActual(emit);
  }

  Future<void> _onDenegarExtension(
      DenegarExtensionQr event,
      Emitter<NotificationState> emit,
      ) async {
    emit(const ExtensionQrProcesando());
    try {
      await _repository.rechazarExtension(event.idSolicitud);
      AppLogger.info(
          _modulo, 'Extension denegada — id_solicitud: ${event.idSolicitud}');
      emit(const ExtensionQrResultado(
        exito: true,
        mensaje: AppStrings.exitoRechazoExtension,
      ));
    } catch (e) {
      AppLogger.error(_modulo, 'Error al rechazar extension: $e');
      emit(const ExtensionQrResultado(
        exito: false,
        mensaje: AppStrings.errorRechazoExtension,
      ));
    }
    _emitirListaActual(emit);
  }

  static String _minutosLabel(int minutos) =>
      minutos == 1 ? '1 minuto' : '$minutos minutos';

  // =========================================================================
  // Helpers privados
  // =========================================================================

  /// Fetches notifications and emits [NuevaNotificacionRecibida] if there is
  /// any new actionable item, otherwise [NotificacionesLoaded].
  /// Never emits [NotificationLoading] to avoid disrupting the UI.
  Future<void> _fetchYClasificar(Emitter<NotificationState> emit) async {
    try {
      final lista = await _repository.obtenerTodas();

      final nuevasAccionables = lista.where((n) {
        final esNueva = !_idsVistos.contains(n.id);
        final esAccionable = !n.leida &&
            (n.tipo == TipoNotificacion.visitanteIngreso ||
                n.tipo == TipoNotificacion.visitanteSalida ||
                n.tipo == TipoNotificacion.solicitudExtension ||
                n.tipo == TipoNotificacion.qrExpiradoTolerancia ||
                n.tipo == TipoNotificacion.solicitudAutorizada ||
                n.tipo == TipoNotificacion.nuevaSolicitudPendiente);
        return esNueva && esAccionable;
      }).toList();

      for (final n in lista) {
        _idsVistos.add(n.id);
      }

      _notificaciones
        ..clear()
        ..addAll(lista);

      final noLeidas = lista.where((n) => !n.leida).length;

      if (nuevasAccionables.isNotEmpty) {
        AppLogger.info(
            _modulo, 'Accionable detectada: ${nuevasAccionables.first.tipo}');
        emit(NuevaNotificacionRecibida(
          notificacion: nuevasAccionables.first,
          todasLasNotificaciones: List.from(_notificaciones),
          noLeidas: noLeidas,
        ));
      } else {
        emit(NotificacionesLoaded(
          notificaciones: List.from(_notificaciones),
          noLeidas: noLeidas,
        ));
      }
    } catch (e) {
      AppLogger.error(_modulo, 'Error en polling (silenciado): $e');
      // Silenciamos para no reemplazar la UI con un estado de error en segundo plano
    }
  }

  void _emitirListaActual(Emitter<NotificationState> emit) {
    emit(NotificacionesLoaded(
      notificaciones: List.from(_notificaciones),
      noLeidas: _notificaciones.where((n) => !n.leida).length,
    ));
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}