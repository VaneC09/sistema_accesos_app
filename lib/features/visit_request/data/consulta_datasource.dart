// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consulta_datasource.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation API data source.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'consulta_model.dart';

class ConsultaDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'CONSULTA_DATASOURCE';

  ConsultaDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<ConsultaResponseModel> registrarConsulta(
      ConsultaRequestModel consulta,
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

    return ConsultaResponseModel.fromJson(
      Map<String, dynamic>.from(body),
    );
  }
}