// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitor_lookup_datasource.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor lookup API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/utils/api_response_helper.dart';
import 'visitor_lookup_model.dart';

class VisitorLookupDatasource {
  final ApiClient _apiClient;

  VisitorLookupDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<VisitorLookupModel> buscarPorCorreo(String correo) async {
    final respuesta = await _apiClient.get(
      '/visitantes/por-correo',
      parametros: {'correo': correo.trim()},
    );
    final data = ApiResponseHelper.extraerMapa(respuesta.data);
    return VisitorLookupModel.fromJson(data);
  }

  Future<VisitorLookupModel> buscarPorCorreoVigilante(String correo) async {
    final respuesta = await _apiClient.get(
      '/vigilante/visitante-por-correo',
      parametros: {'correo': correo.trim()},
    );
    final data = ApiResponseHelper.extraerMapa(respuesta.data);
    return VisitorLookupModel.fromJson(data);
  }
}
