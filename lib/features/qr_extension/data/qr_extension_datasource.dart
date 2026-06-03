// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_extension_datasource.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR extension API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_logger.dart';
import 'qr_extension_model.dart';

class QrExtensionDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'QR_EXTENSION_DATASOURCE';

  QrExtensionDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<QrExtensionModel> extenderQr({
    required int idSolicitud,
    required int minutosExtra,
  }) async {
    AppLogger.info(_modulo, 'Extendiendo QR solicitud: $idSolicitud');

    final respuesta = await _apiClient.post(
      '/solicitudes/$idSolicitud/extender-qr',
      datos: {'minutos_extra': minutosExtra},
    );

    final body = respuesta.data;
    if (body is! Map) {
      return const QrExtensionModel(minutosExtra: 30, extendidos: 0);
    }

    AppLogger.info(_modulo, 'QR extendido exitosamente');
    return QrExtensionModel.fromJson(
      Map<String, dynamic>.from(body),
      idSolicitudFallback: idSolicitud,
    );
  }
}
