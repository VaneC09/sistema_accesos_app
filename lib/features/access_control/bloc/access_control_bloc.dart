// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : access_control_bloc.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Access control BLoC (RF-022, RF-025).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../business/qr_validator.dart';
import '../business/today_visits_rules.dart';
import '../data/access_model.dart';
import '../data/access_repository.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/errors/bloc_error_helper.dart';

// ── Events ───────────────────────────────────────────────────────────────────
abstract class AccessControlEvent extends Equatable {
  const AccessControlEvent();

  @override
  List<Object?> get props => [];
}

class EscanearQr extends AccessControlEvent {
  final String codigoQr;
  final String telefono;
  final String area;

  const EscanearQr({
    required this.codigoQr,
    required this.telefono,
    required this.area,
  });

  @override
  List<Object?> get props => [codigoQr, telefono, area];
}

class RegistroManual extends AccessControlEvent {
  final String codigoNumerico;
  final String telefono;
  final String area;

  const RegistroManual({
    required this.codigoNumerico,
    required this.telefono,
    required this.area,
  });

  @override
  List<Object?> get props => [codigoNumerico, telefono, area];
}

class CargarVisitasHoy extends AccessControlEvent {
  final String telefono;

  const CargarVisitasHoy({required this.telefono});

  @override
  List<Object?> get props => [telefono];
}

class ResetAcceso extends AccessControlEvent {}

/// Event to explicitly register visit entry
class RegistrarEntrada extends AccessControlEvent {
  final int idQr;
  final String telefono;
  final String area;

  const RegistrarEntrada({required this.idQr, required this.telefono, required this.area});

  @override
  List<Object?> get props => [idQr, telefono, area];
}

/// Event to explicitly register visit exit
class RegistrarSalida extends AccessControlEvent {
  final int idQr;
  final String telefono;
  final String area;

  const RegistrarSalida({required this.idQr, required this.telefono, required this.area});

  @override
  List<Object?> get props => [idQr, telefono, area];
}

// ── States ───────────────────────────────────────────────────────────────────
abstract class AccessControlState extends Equatable {
  const AccessControlState();

  @override
  List<Object?> get props => [];
}

class AccessControlInitial extends AccessControlState {}

class AccessControlLoading extends AccessControlState {}

class QrEscaneadoSuccess extends AccessControlState {
  final QrScanResultModel resultado;

  const QrEscaneadoSuccess({required this.resultado});

  @override
  List<Object?> get props => [resultado];
}

class VisitasHoyLoaded extends AccessControlState {
  final List<VisitaHoyModel> visitas;

  const VisitasHoyLoaded({required this.visitas});

  @override
  List<Object?> get props => [visitas];
}

class AccessControlError extends AccessControlState {
  final String mensaje;

  const AccessControlError({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

/// State emitted when backend successfully processes entry or exit
class AccesoRegistrado extends AccessControlState {
  final String mensaje;
  final String tipo; // 'entrada' o 'salida'

  const AccesoRegistrado({required this.mensaje, required this.tipo});

  @override
  List<Object?> get props => [mensaje, tipo];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────
class AccessControlBloc extends Bloc<AccessControlEvent, AccessControlState> {
  static const String _modulo = 'ACCESS_CONTROL_BLOC';
  final AccessRepository _repository;

  AccessControlBloc({AccessRepository? repository})
      : _repository = repository ?? AccessRepository(),
        super(AccessControlInitial()) {
    on<EscanearQr>(_onEscanearQr);
    on<RegistroManual>(_onRegistroManual);
    on<CargarVisitasHoy>(_onCargarVisitasHoy);
    on<ResetAcceso>(_onReset);
    on<RegistrarEntrada>(_onRegistrarEntrada);
    on<RegistrarSalida>(_onRegistrarSalida);
  }

  Future<void> _onEscanearQr(
      EscanearQr event,
      Emitter<AccessControlState> emit,
      ) async {
    try {
      QrValidator.validarCodigoQr(event.codigoQr);
      QrValidator.validarTelefonoVigilante(event.telefono);

      emit(AccessControlLoading());

      final resultado = await _repository.escanearQr(
        codigoQr: event.codigoQr,
        telefono: event.telefono,
        area: event.area,
      );

      AppLogger.info(
        _modulo,
        'QR escaneado — acceso: ${resultado.accesoConcedido}',
      );
      emit(QrEscaneadoSuccess(resultado: resultado));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'escanear QR');
      emit(AccessControlError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible validar el QR. Intente nuevamente',
        ),
      ));
    }
  }

  Future<void> _onRegistroManual(
      RegistroManual event,
      Emitter<AccessControlState> emit,
      ) async {
    try {
      QrValidator.validarCodigoNumerico(event.codigoNumerico);
      QrValidator.validarTelefonoVigilante(event.telefono);

      emit(AccessControlLoading());

      final resultado = await _repository.registroManual(
        codigoNumerico: event.codigoNumerico,
        telefono: event.telefono,
        area: event.area,
      );

      AppLogger.info(
        _modulo,
        'Registro manual — acceso: ${resultado.accesoConcedido}',
      );
      emit(QrEscaneadoSuccess(resultado: resultado));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'registro manual');
      emit(AccessControlError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible registrar el acceso. Intente nuevamente',
        ),
      ));
    }
  }

  Future<void> _onCargarVisitasHoy(
      CargarVisitasHoy event,
      Emitter<AccessControlState> emit,
      ) async {
    try {
      emit(AccessControlLoading());

      final visitas = await _repository.obtenerVisitasHoy(
        telefono: event.telefono,
      );

      final visibles = TodayVisitsRules.filtrarYOrdenar(visitas);
      AppLogger.info(_modulo, 'Visitas del día visibles: ${visibles.length}');
      emit(VisitasHoyLoaded(visitas: visibles));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'cargar visitas hoy');
      emit(AccessControlError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto:
              'No fue posible obtener las visitas. Intente nuevamente',
        ),
      ));
    }
  }

  void _onReset(
      ResetAcceso event,
      Emitter<AccessControlState> emit,
      ) {
    emit(AccessControlInitial());
  }

  Future<void> _onRegistrarEntrada(
      RegistrarEntrada event,
      Emitter<AccessControlState> emit,
      ) async {
    try {
      emit(AccessControlLoading());
      await _repository.registrarEntrada(
        idQr: event.idQr,
        telefono: event.telefono,
        area: event.area,
      );
      AppLogger.info(_modulo, 'Entrada registrada — id_qr: ${event.idQr}');
      emit(const AccesoRegistrado(mensaje: 'Entrada registrada correctamente', tipo: 'entrada'));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'registrar entrada');
      emit(AccessControlError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto: 'No fue posible registrar la entrada',
        ),
      ));
    }
  }

  Future<void> _onRegistrarSalida(
      RegistrarSalida event,
      Emitter<AccessControlState> emit,
      ) async {
    try {
      emit(AccessControlLoading());
      await _repository.registrarSalida(
        idQr: event.idQr,
        telefono: event.telefono,
        area: event.area,
      );
      AppLogger.info(_modulo, 'Salida registrada — id_qr: ${event.idQr}');
      emit(const AccesoRegistrado(mensaje: 'Salida registrada correctamente', tipo: 'salida'));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'registrar salida');
      emit(AccessControlError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto: 'No fue posible registrar la salida',
        ),
      ));
    }
  }
}