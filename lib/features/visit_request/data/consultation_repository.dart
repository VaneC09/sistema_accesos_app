// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consultation_repository.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation repository.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'consultation_datasource.dart';
import 'consultation_model.dart';

class ConsultationRepository {
  final ConsultationDatasource _datasource;
  static const String _modulo = 'CONSULTA_REPOSITORY';

  ConsultationRepository({ConsultationDatasource? datasource})
      : _datasource = datasource ?? ConsultationDatasource();

  Future<ConsultationResponseModel> registrarConsulta(
      ConsultationRequestModel consulta,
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