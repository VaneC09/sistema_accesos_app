// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : confirmation_datasource.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Confirmation API data source.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/utils/api_response_helper.dart';
import 'confirmation_model.dart';

class ConfirmationDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'CONFIRMATION_DATASOURCE';

  ConfirmationDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  // Confirmar llegada al área — RF-051
  Future<ConfirmationModel> confirmarLlegadaArea(int idSolicitud) async {
    AppLogger.info(_modulo, 'Confirmando llegada área: $idSolicitud');

    final respuesta = await _apiClient.post(
      '/visitas/$idSolicitud/confirmar-llegada',
    );

    return ConfirmationModel.fromJson(
      ApiResponseHelper.extraerMapa(respuesta.data),
    );
  }

  // Confirmar salida del área — RF-052
  Future<ConfirmationModel> confirmarSalidaArea(int idSolicitud) async {
    AppLogger.info(_modulo, 'Confirmando salida área: $idSolicitud');

    final respuesta = await _apiClient.post(
      '/visitas/$idSolicitud/confirmar-salida',
    );

    return ConfirmationModel.fromJson(
      ApiResponseHelper.extraerMapa(respuesta.data),
    );
  }

  // Obtener visitas activas del anfitrión
  Future<List<ConfirmationModel>> obtenerVisitasActivas() async {
    AppLogger.info(_modulo, 'Obteniendo visitas activas');

    final respuesta = await _apiClient.get('/visitas/activas');

    final lista = ApiResponseHelper.extraerLista(respuesta.data);

    return lista
        .map((v) => ConfirmationModel.fromJson(v as Map<String, dynamic>))
        .toList();
  }
}