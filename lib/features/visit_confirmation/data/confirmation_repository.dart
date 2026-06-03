// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : confirmation_repository.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Confirmation repository.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import '../business/visit_confirmation_rules.dart';
import 'confirmation_datasource.dart';
import 'confirmation_model.dart';

class ConfirmationRepository {
  final ConfirmationDatasource _datasource;
  static const String _modulo = 'CONFIRMATION_REPOSITORY';

  ConfirmationRepository({ConfirmationDatasource? datasource})
      : _datasource = datasource ?? ConfirmationDatasource();

  Future<ConfirmationModel> confirmarLlegadaArea(
    int idSolicitud, {
    ConfirmationModel? visitaActual,
  }) async {
    if (visitaActual != null) {
      if (!VisitConfirmationRules.puedeConfirmarLlegada(visitaActual)) {
        throw const ValidationException(
          mensaje: 'La llegada al encuentro ya fue registrada.',
        );
      }
    }
    try {
      return await _datasource.confirmarLlegadaArea(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al confirmar llegada: $e');
      throw const ServerException(
        mensaje: 'No fue posible registrar llegada',
      );
    }
  }

  Future<ConfirmationModel> confirmarSalidaArea(
    int idSolicitud, {
    ConfirmationModel? visitaActual,
  }) async {
    if (visitaActual != null) {
      if (!VisitConfirmationRules.puedeConfirmarSalida(visitaActual)) {
        throw const ValidationException(
          mensaje: 'La salida del encuentro ya fue registrada.',
        );
      }
    }
    try {
      return await _datasource.confirmarSalidaArea(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al confirmar salida: $e');
      throw const ServerException(
        mensaje: 'No fue posible registrar salida',
      );
    }
  }

  Future<List<ConfirmationModel>> obtenerVisitasActivas() async {
    try {
      return await _datasource.obtenerVisitasActivas();
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener visitas activas: $e');
      throw const ServerException(
        mensaje: 'No fue posible obtener las visitas activas',
      );
    }
  }
}