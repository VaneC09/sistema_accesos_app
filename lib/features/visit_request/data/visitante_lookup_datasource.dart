// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitante_lookup_datasource.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor lookup API data source.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/utils/api_response_helper.dart';
import 'visitante_lookup_model.dart';

class VisitanteLookupDatasource {
  final ApiClient _apiClient;

  VisitanteLookupDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<VisitanteLookupModel> buscarPorCorreo(String correo) async {
    final respuesta = await _apiClient.get(
      '/visitantes/por-correo',
      parametros: {'correo': correo.trim()},
    );
    final data = ApiResponseHelper.extraerMapa(respuesta.data);
    return VisitanteLookupModel.fromJson(data);
  }

  Future<VisitanteLookupModel> buscarPorCorreoVigilante(String correo) async {
    final respuesta = await _apiClient.get(
      '/vigilante/visitante-por-correo',
      parametros: {'correo': correo.trim()},
    );
    final data = ApiResponseHelper.extraerMapa(respuesta.data);
    return VisitanteLookupModel.fromJson(data);
  }
}
