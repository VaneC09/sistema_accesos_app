// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_authorization_bloc.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Authorization BLoC (RF-019, RF-020).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/authorization_model.dart';
import '../data/authorization_repository.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/errors/bloc_error_helper.dart';

// ── Events ───────────────────────────────────────────────────────────────────
abstract class VisitAuthorizationEvent extends Equatable {
  const VisitAuthorizationEvent();

  @override
  List<Object?> get props => [];
}

class CargarPendientes extends VisitAuthorizationEvent {}

class CargarDetalle extends VisitAuthorizationEvent {
  final int idSolicitud;

  const CargarDetalle({required this.idSolicitud});

  @override
  List<Object?> get props => [idSolicitud];
}

class AutorizarSolicitud extends VisitAuthorizationEvent {
  final int idSolicitud;

  const AutorizarSolicitud({required this.idSolicitud});

  @override
  List<Object?> get props => [idSolicitud];
}

class RechazarSolicitud extends VisitAuthorizationEvent {
  final int idSolicitud;
  final String motivo;

  const RechazarSolicitud({
    required this.idSolicitud,
    required this.motivo,
  });

  @override
  List<Object?> get props => [idSolicitud, motivo];
}

// ── States ───────────────────────────────────────────────────────────────────
abstract class VisitAuthorizationState extends Equatable {
  const VisitAuthorizationState();

  @override
  List<Object?> get props => [];
}

class VisitAuthorizationInitial extends VisitAuthorizationState {}

class VisitAuthorizationLoading extends VisitAuthorizationState {}

class PendientesLoaded extends VisitAuthorizationState {
  final List<AuthorizationModel> pendientes;

  const PendientesLoaded({required this.pendientes});

  @override
  List<Object?> get props => [pendientes];
}

class DetalleLoaded extends VisitAuthorizationState {
  final AuthorizationModel solicitud;

  const DetalleLoaded({required this.solicitud});

  @override
  List<Object?> get props => [solicitud];
}

class AutorizacionSuccess extends VisitAuthorizationState {
  final String mensaje;

  const AutorizacionSuccess({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

class VisitAuthorizationError extends VisitAuthorizationState {
  final String mensaje;

  const VisitAuthorizationError({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────
class VisitAuthorizationBloc
    extends Bloc<VisitAuthorizationEvent, VisitAuthorizationState> {
  static const String _modulo = 'VISIT_AUTHORIZATION_BLOC';
  final AuthorizationRepository _repository;

  VisitAuthorizationBloc({AuthorizationRepository? repository})
      : _repository = repository ?? AuthorizationRepository(),
        super(VisitAuthorizationInitial()) {
    on<CargarPendientes>(_onCargarPendientes);
    on<CargarDetalle>(_onCargarDetalle);
    on<AutorizarSolicitud>(_onAutorizar);
    on<RechazarSolicitud>(_onRechazar);
  }

  Future<void> _onCargarPendientes(
      CargarPendientes event,
      Emitter<VisitAuthorizationState> emit,
      ) async {
    emit(VisitAuthorizationLoading());
    try {
      final pendientes = await _repository.obtenerPendientes();
      AppLogger.info(_modulo, 'Pendientes cargados: ${pendientes.length}');
      emit(PendientesLoaded(pendientes: pendientes));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'cargar pendientes');
      emit(VisitAuthorizationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible obtener las solicitudes. Intente nuevamente',
        ),
      ));
    }
  }

  Future<void> _onCargarDetalle(
      CargarDetalle event,
      Emitter<VisitAuthorizationState> emit,
      ) async {
    emit(VisitAuthorizationLoading());
    try {
      final solicitud = await _repository.obtenerDetalle(event.idSolicitud);
      emit(DetalleLoaded(solicitud: solicitud));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'cargar detalle');
      emit(VisitAuthorizationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible obtener el detalle. Intente nuevamente',
        ),
      ));
    }
  }

  Future<void> _onAutorizar(
      AutorizarSolicitud event,
      Emitter<VisitAuthorizationState> emit,
      ) async {
    emit(VisitAuthorizationLoading());
    try {
      await _repository.autorizar(event.idSolicitud);
      AppLogger.info(_modulo, 'Solicitud autorizada: ${event.idSolicitud}');
      emit(const AutorizacionSuccess(
        mensaje: 'Su solicitud ha sido autorizada. Ya puedes enviar el código QR a tu visitante',
      ));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'autorizar');
      emit(VisitAuthorizationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible autorizar la solicitud. Intente nuevamente',
        ),
      ));
    }
  }

  Future<void> _onRechazar(
      RechazarSolicitud event,
      Emitter<VisitAuthorizationState> emit,
      ) async {
    emit(VisitAuthorizationLoading());
    try {
      await _repository.rechazar(event.idSolicitud, event.motivo);
      AppLogger.info(_modulo, 'Solicitud rechazada: ${event.idSolicitud}');
      emit(const AutorizacionSuccess(
        mensaje: 'Su solicitud fue rechazada',
      ));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'rechazar');
      emit(VisitAuthorizationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible rechazar la solicitud. Intente nuevamente',
        ),
      ));
    }
  }
}