// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consulta_bloc.dart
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
import '../business/solicitud_pre_registro_service.dart';
import '../data/consulta_model.dart';
import '../data/consulta_repository.dart';
import '../data/visit_request_model.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class ConsultaEvent extends Equatable {
  const ConsultaEvent();

  @override
  List<Object?> get props => [];
}

class ConsultaSubmitted extends ConsultaEvent {
  final ConsultaRequestModel consulta;

  const ConsultaSubmitted({required this.consulta});

  @override
  List<Object?> get props => [consulta];
}

class ConsultaReset extends ConsultaEvent {}

// ── States ───────────────────────────────────────────────────────────────────

abstract class ConsultaState extends Equatable {
  const ConsultaState();

  @override
  List<Object?> get props => [];
}

class ConsultaInitial extends ConsultaState {}

class ConsultaLoading extends ConsultaState {}

class ConsultaSuccess extends ConsultaState {
  final ConsultaResponseModel resultado;

  const ConsultaSuccess({required this.resultado});

  @override
  List<Object?> get props => [resultado];
}

class ConsultaError extends ConsultaState {
  final String mensaje;

  const ConsultaError({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────

class ConsultaBloc extends Bloc<ConsultaEvent, ConsultaState> {
  final ConsultaRepository _repository;
  static const String _modulo = 'CONSULTA_BLOC';

  ConsultaBloc({ConsultaRepository? repository})
      : _repository = repository ?? ConsultaRepository(),
        super(ConsultaInitial()) {
    on<ConsultaSubmitted>(_onConsultaSubmitted);
    on<ConsultaReset>(_onConsultaReset);
  }

  Future<void> _onConsultaSubmitted(
      ConsultaSubmitted event,
      Emitter<ConsultaState> emit,
      ) async {
    try {
      emit(ConsultaLoading());

      final preRegistro = await SolicitudPreRegistroService.revisarAntesDeEnviar(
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
      SolicitudPreRegistroService.lanzarSiBloqueado(preRegistro);

      final resultado = await _repository.registrarConsulta(event.consulta);

      AppLogger.info(
        _modulo,
        'Visita de consulta registrada: ${resultado.folio}',
      );

      emit(ConsultaSuccess(resultado: resultado));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'registrar consulta');
      emit(ConsultaError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible registrar la visita de consulta. Intente nuevamente',
        ),
      ));
    }
  }

  void _onConsultaReset(
      ConsultaReset event,
      Emitter<ConsultaState> emit,
      ) {
    emit(ConsultaInitial());
  }
}