// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consulta_repository.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation repository.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'consulta_datasource.dart';
import 'consulta_model.dart';

class ConsultaRepository {
  final ConsultaDatasource _datasource;
  static const String _modulo = 'CONSULTA_REPOSITORY';

  ConsultaRepository({ConsultaDatasource? datasource})
      : _datasource = datasource ?? ConsultaDatasource();

  Future<ConsultaResponseModel> registrarConsulta(
      ConsultaRequestModel consulta,
      ) async {
    try {
      return await _datasource.registrarConsulta(consulta);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al registrar consulta: $e');
      throw const ServerException(
        mensaje:
        'No fue posible registrar la visita de consulta. Intente nuevamente',
      );
    }
  }
}