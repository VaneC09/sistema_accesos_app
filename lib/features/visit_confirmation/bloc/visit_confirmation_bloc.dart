// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_confirmation_bloc.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit confirmation BLoC (RF-026).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/confirmation_model.dart';
import '../data/confirmation_repository.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/errors/bloc_error_helper.dart';

// ── Events ───────────────────────────────────────────────────────────────────
abstract class VisitConfirmationEvent extends Equatable {
  const VisitConfirmationEvent();

  @override
  List<Object?> get props => [];
}

class CargarVisitasActivas extends VisitConfirmationEvent {}

class ConfirmarLlegadaArea extends VisitConfirmationEvent {
  final int idSolicitud;
  final ConfirmationModel? visita;

  const ConfirmarLlegadaArea({
    required this.idSolicitud,
    this.visita,
  });

  @override
  List<Object?> get props => [idSolicitud, visita];
}

class ConfirmarSalidaArea extends VisitConfirmationEvent {
  final int idSolicitud;
  final ConfirmationModel? visita;

  const ConfirmarSalidaArea({
    required this.idSolicitud,
    this.visita,
  });

  @override
  List<Object?> get props => [idSolicitud, visita];
}

// ── States ───────────────────────────────────────────────────────────────────
abstract class VisitConfirmationState extends Equatable {
  const VisitConfirmationState();

  @override
  List<Object?> get props => [];
}

class VisitConfirmationInitial extends VisitConfirmationState {}

class VisitConfirmationLoading extends VisitConfirmationState {}

class VisitasActivasLoaded extends VisitConfirmationState {
  final List<ConfirmationModel> visitas;

  const VisitasActivasLoaded({required this.visitas});

  @override
  List<Object?> get props => [visitas];
}

class ConfirmationSuccess extends VisitConfirmationState {
  final String mensaje;
  final ConfirmationModel confirmacion;

  const ConfirmationSuccess({
    required this.mensaje,
    required this.confirmacion,
  });

  @override
  List<Object?> get props => [mensaje, confirmacion];
}

class VisitConfirmationError extends VisitConfirmationState {
  final String mensaje;

  const VisitConfirmationError({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────
class VisitConfirmationBloc
    extends Bloc<VisitConfirmationEvent, VisitConfirmationState> {
  static const String _modulo = 'VISIT_CONFIRMATION_BLOC';
  final ConfirmationRepository _repository;

  VisitConfirmationBloc({ConfirmationRepository? repository})
      : _repository = repository ?? ConfirmationRepository(),
        super(VisitConfirmationInitial()) {
    on<CargarVisitasActivas>(_onCargarVisitasActivas);
    on<ConfirmarLlegadaArea>(_onConfirmarLlegada);
    on<ConfirmarSalidaArea>(_onConfirmarSalida);
  }

  Future<void> _onCargarVisitasActivas(
      CargarVisitasActivas event,
      Emitter<VisitConfirmationState> emit,
      ) async {
    emit(VisitConfirmationLoading());
    try {
      final visitas = await _repository.obtenerVisitasActivas();
      emit(VisitasActivasLoaded(visitas: visitas));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'cargar visitas activas');
      emit(VisitConfirmationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto: 'No fue posible obtener las visitas activas',
        ),
      ));
    }
  }

  Future<void> _onConfirmarLlegada(
      ConfirmarLlegadaArea event,
      Emitter<VisitConfirmationState> emit,
      ) async {
    emit(VisitConfirmationLoading());
    try {
      final confirmacion =
      await _repository.confirmarLlegadaArea(
        event.idSolicitud,
        visitaActual: event.visita,
      );
      AppLogger.info(_modulo, 'Llegada confirmada: ${event.idSolicitud}');
      emit(ConfirmationSuccess(
        mensaje: 'Visita confirmada en oficina',
        confirmacion: confirmacion,
      ));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'confirmar llegada');
      emit(VisitConfirmationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto: 'No fue posible registrar llegada',
        ),
      ));
    }
  }

  Future<void> _onConfirmarSalida(
      ConfirmarSalidaArea event,
      Emitter<VisitConfirmationState> emit,
      ) async {
    emit(VisitConfirmationLoading());
    try {
      final confirmacion =
      await _repository.confirmarSalidaArea(
        event.idSolicitud,
        visitaActual: event.visita,
      );
      AppLogger.info(_modulo, 'Salida confirmada: ${event.idSolicitud}');
      emit(ConfirmationSuccess(
        mensaje: 'Salida del visitante registrada correctamente',
        confirmacion: confirmacion,
      ));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'confirmar salida');
      emit(VisitConfirmationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto: 'No fue posible registrar salida',
        ),
      ));
    }
  }
}