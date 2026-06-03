// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_extension_bloc.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR extension BLoC (RF-018, RF-038).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/qr_extension_model.dart';
import '../data/qr_extension_repository.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/errors/bloc_error_helper.dart';

// ── Events ───────────────────────────────────────────────────────────────────
abstract class QrExtensionEvent extends Equatable {
  const QrExtensionEvent();

  @override
  List<Object?> get props => [];
}

class ExtenderVigenciaQr extends QrExtensionEvent {
  final int idSolicitud;
  final int minutosExtra;

  const ExtenderVigenciaQr({
    required this.idSolicitud,
    required this.minutosExtra,
  });

  @override
  List<Object?> get props => [idSolicitud, minutosExtra];
}

class ResetExtension extends QrExtensionEvent {}

// ── States ───────────────────────────────────────────────────────────────────
abstract class QrExtensionState extends Equatable {
  const QrExtensionState();

  @override
  List<Object?> get props => [];
}

class QrExtensionInitial extends QrExtensionState {}

class QrExtensionLoading extends QrExtensionState {}

class QrExtensionSuccess extends QrExtensionState {
  final QrExtensionModel resultado;

  const QrExtensionSuccess({required this.resultado});

  @override
  List<Object?> get props => [resultado];
}

class QrExtensionError extends QrExtensionState {
  final String mensaje;

  const QrExtensionError({required this.mensaje});

  @override
  List<Object?> get props => [mensaje];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────
class QrExtensionBloc extends Bloc<QrExtensionEvent, QrExtensionState> {
  static const String _modulo = 'QR_EXTENSION_BLOC';
  final QrExtensionRepository _repository;

  QrExtensionBloc({QrExtensionRepository? repository})
      : _repository = repository ?? QrExtensionRepository(),
        super(QrExtensionInitial()) {
    on<ExtenderVigenciaQr>(_onExtender);
    on<ResetExtension>(_onReset);
  }

  Future<void> _onExtender(
      ExtenderVigenciaQr event,
      Emitter<QrExtensionState> emit,
      ) async {
    emit(QrExtensionLoading());
    try {
      final resultado = await _repository.extenderQr(
        idSolicitud: event.idSolicitud,
        minutosExtra: event.minutosExtra,
      );
      AppLogger.info(_modulo, 'QR extendido: ${event.idSolicitud}');
      emit(QrExtensionSuccess(resultado: resultado));
    } catch (e) {
      BlocErrorHelper.registrar(_modulo, e, operacion: 'extender QR');
      emit(QrExtensionError(
        mensaje: BlocErrorHelper.mensajeParaUsuario(
          e,
          mensajePorDefecto: 'No fue posible extender la vigencia del QR.',
        ),
      ));
    }
  }

  void _onReset(
      ResetExtension event,
      Emitter<QrExtensionState> emit,
      ) {
    emit(QrExtensionInitial());
  }
}