// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consultation_datasource.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'consultation_model.dart';

class ConsultationDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'CONSULTA_DATASOURCE';

  ConsultationDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<ConsultationResponseModel> registrarConsulta(
      ConsultationRequestModel consulta,
      ) async {
    AppLogger.info(_modulo, 'Registrando visita espontánea de consulta');

    final respuesta = await _apiClient.post(
      '/vigilante/consulta',
      datos: consulta.toJson(),
    );

    final codigo = respuesta.statusCode ?? 0;
    if (codigo == 204 || respuesta.data == null || respuesta.data == '') {
      throw ServerException(
        mensaje:
            'El servidor no devolvió datos (HTTP $codigo). Verifique que Laravel esté actualizado y la ruta POST /api/vigilante/consulta exista.',
      );
    }

    final body = respuesta.data;
    if (body is! Map) {
      throw ServerException(
        mensaje:
            'Respuesta inválida del servidor (HTTP $codigo). Reinicie el API.',
      );
    }

    return ConsultationResponseModel.fromJson(
      Map<String, dynamic>.from(body),
    );
  }
}