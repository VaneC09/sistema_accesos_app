// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : bloc_error_helper.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Core shared module — Bloc Error Helper.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'app_exceptions.dart';
import 'app_logger.dart';
import 'error_message_presenter.dart';

/// BLoC helper: technical logging and UX message.
class BlocErrorHelper {
  BlocErrorHelper._();

  /// Gets detail text for error state (no technical jargon).
  static String mensajeParaUsuario(
    Object error, {
    String mensajePorDefecto =
        'No fue posible completar la acción. Intente nuevamente',
  }) {
    if (error is ValidationException) {
      return ErrorMessagePresenter.desdeTexto(
        error.mensaje,
        tipo: ValidationException,
      ).detalle;
    }
    if (error is AppException) {
      return ErrorMessagePresenter.desdeExcepcion(error).detalle;
    }
    return ErrorMessagePresenter.desdeTexto(mensajePorDefecto).detalle;
  }

  /// Logs failure at the appropriate level (MPF §6.3.5 + §6.6).
  static void registrar(
    String modulo,
    Object error, {
    String? operacion,
  }) {
    final prefijo = operacion != null ? '$operacion — ' : '';
    if (error is ValidationException) {
      AppLogger.warning(
        modulo,
        '$prefijo${AppLogger.sanitizar(error.mensaje)}',
      );
      return;
    }
    if (error is AppException) {
      AppLogger.error(
        modulo,
        '$prefijo${AppLogger.sanitizar(error.mensaje)}',
      );
      return;
    }
    AppLogger.error(
      modulo,
      '$prefijo${AppLogger.sanitizar(error.toString())}',
    );
  }
}
