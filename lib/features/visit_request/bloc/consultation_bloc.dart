// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consultation_bloc.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation visit BLoC (RF-014).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_logger.dart';
import '../../../core/errors/bloc_error_helper.dart';
import '../business/visit_pre_registration_service.dart';
import '../data/consultation_model.dart';
import '../data/consultation_repository.dart';
import '../data/visit_request_model.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class ConsultationEvent extends Equatable {
  const ConsultationEvent();

  @override
  List<Object?> get props => [];
}

class ConsultationSubmitted extends ConsultationEvent {
  final ConsultationRequestModel consulta;

  const ConsultationSubmitted({required this.consulta});

  @override
  List<Object?> get props => [consulta];
}

class ConsultationReset extends ConsultationEvent {}

// ── States ───────────────────────────────────────────────────────────────────

abstract class ConsultationState extends Equatable {
  const ConsultationState();

  @override
  List<Object?> get props => [];
}

class ConsultationInitial extends ConsultationState {}

class ConsultationLoading extends ConsultationState {}

class ConsultationSuccess extends ConsultationState {
  final ConsultationResponseModel resultado;

  const ConsultationSuccess({required this.resultado});

  @override
  List<Object?> get props => [resultado];
}

class ConsultationError extends ConsultationState {
  final String mensaje;

  const ConsultationError({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────

class ConsultationBloc extends Bloc<ConsultationEvent, ConsultationState> {
  final ConsultationRepository _repository;
  static const String _modulo = 'CONSULTA_BLOC';

  ConsultationBloc({ConsultationRepository? repository})
      : _repository = repository ?? ConsultationRepository(),
        super(ConsultationInitial()) {
    on<ConsultationSubmitted>(_onConsultationSubmitted);
    on<ConsultationReset>(_onConsultationReset);
  }

  Future<void> _onConsultationSubmitted(
      ConsultationSubmitted event,
      Emitter<ConsultationState> emit,
      ) async {
    try {
      emit(ConsultationLoading());

      final preRegistro = await VisitPreRegistrationService.revisarAntesDeEnviar(
        visitantes: [
          VisitanteModel(
            nombre: event.consulta.nombreVisitante,
            apellidos: event.consulta.apellidosVisitante,
            correo: event.consulta.correoVisitante,
          ),
        ],
        esGrupal: false,
        usarRutaVigilante: true,
      );
      VisitPreRegistrationService.lanzarSiBloqueado(preRegistro);

      final resultado = await _repository.registrarConsulta(event.consulta);

      AppLogger.info(
        _modulo,
        'Visita de consulta registrada: ${resultado.folio}',
      );

      emit(ConsultationSuccess(resultado: resultado));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'registrar consulta');
      emit(ConsultationError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible registrar la visita de consulta. Intente nuevamente',
        ),
      ));
    }
  }

  void _onConsultationReset(
      ConsultationReset event,
      Emitter<ConsultationState> emit,
      ) {
    emit(ConsultationInitial());
  }
}