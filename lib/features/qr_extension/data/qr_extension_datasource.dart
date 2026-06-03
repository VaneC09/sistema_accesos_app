// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_extension_datasource.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR extension API data source.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_logger.dart';
import 'qr_extension_model.dart';

class QrExtensionDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'QR_EXTENSION_DATASOURCE';

  QrExtensionDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  // Extender vigencia del QR
  Future<QrExtensionModel> extenderQr({
    required int idSolicitud,
    required int minutosExtra,
  }) async {
    AppLogger.info(_modulo, 'Extendiendo QR solicitud: $idSolicitud');

    final respuesta = await _apiClient.post(
      '/solicitudes/$idSolicitud/extender-qr',
      datos: {'minutos_extra': minutosExtra},
    );

    AppLogger.info(_modulo, 'QR extendido exitosamente');
    return QrExtensionModel.fromJson(
      respuesta.data as Map<String, dynamic>,
    );
  }
}