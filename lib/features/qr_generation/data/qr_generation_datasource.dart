// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_generation_datasource.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR generation API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/utils/api_response_helper.dart';
import 'qr_generation_model.dart';

class QrGenerationDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'QR_GENERATION_DATASOURCE';

  QrGenerationDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  // Fetch QR for an authorized request
  Future<List<QrGenerationModel>> obtenerQrSolicitud(
      int idSolicitud,
      ) async {
    AppLogger.info(_modulo, 'Obteniendo QR solicitud: $idSolicitud');

    final respuesta = await _apiClient.get(
      '/solicitudes/$idSolicitud/qr',
    );

    final lista = ApiResponseHelper.extraerLista(respuesta.data);
    return lista
        .map((q) => QrGenerationModel.fromJson(q as Map<String, dynamic>))
        .toList();
  }

  // Send QR by email
  Future<void> enviarQr(int idSolicitud) async {
    AppLogger.info(_modulo, 'Enviando QR: $idSolicitud');
    await _apiClient.post('/solicitudes/$idSolicitud/enviar-qr');
    AppLogger.info(_modulo, 'QR enviado: $idSolicitud');
  }

  // Resend QR
  Future<void> reenviarQr(int idSolicitud) async {
    AppLogger.info(_modulo, 'Reenviando QR: $idSolicitud');
    await _apiClient.post('/solicitudes/$idSolicitud/reenviar-qr');
    AppLogger.info(_modulo, 'QR reenviado: $idSolicitud');
  }
}