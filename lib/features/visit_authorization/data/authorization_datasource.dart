// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : authorization_datasource.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Authorization API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/utils/api_response_helper.dart';
import 'authorization_model.dart';

class AuthorizationDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'AUTHORIZATION_DATASOURCE';

  AuthorizationDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<List<AuthorizationModel>> obtenerPendientes() async {
    AppLogger.info(_modulo, 'Obteniendo solicitudes pendientes');

    final respuesta = await _apiClient.get('/autorizador/solicitudes');

    return ApiResponseHelper.parsePaginatedItems(respuesta.data)
        .map(AuthorizationModel.fromJson)
        .toList();
  }

  Future<AuthorizationModel> obtenerDetalle(int idSolicitud) async {
    AppLogger.info(_modulo, 'Obteniendo detalle de solicitud: $idSolicitud');

    final respuesta = await _apiClient.get('/solicitudes/$idSolicitud');

    final data = respuesta.data as Map<String, dynamic>;
    final solicitudJson = data['data'] as Map<String, dynamic>;

    return AuthorizationModel.fromJson(solicitudJson);
  }

  Future<void> autorizar(int idSolicitud) async {
    AppLogger.info(_modulo, 'Autorizando solicitud: $idSolicitud');

    await _apiClient.post('/autorizador/$idSolicitud/autorizar');
  }

  Future<void> rechazar(int idSolicitud, String motivo) async {
    AppLogger.info(_modulo, 'Rechazando solicitud: $idSolicitud');

    await _apiClient.post(
      '/autorizador/$idSolicitud/rechazar',
      datos: {
        'motivo': motivo,
      },
    );
  }
}