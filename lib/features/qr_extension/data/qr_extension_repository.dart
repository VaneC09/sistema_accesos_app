// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_extension_repository.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR extension repository.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'qr_extension_datasource.dart';
import 'qr_extension_model.dart';

class QrExtensionRepository {
  final QrExtensionDatasource _datasource;
  static const String _modulo = 'QR_EXTENSION_REPOSITORY';

  QrExtensionRepository({QrExtensionDatasource? datasource})
      : _datasource = datasource ?? QrExtensionDatasource();

  Future<QrExtensionModel> extenderQr({
    required int idSolicitud,
    required int minutosExtra,
  }) async {
    try {
      return await _datasource.extenderQr(
        idSolicitud: idSolicitud,
        minutosExtra: minutosExtra,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al extender QR: $e');
      throw const ServerException(
        mensaje: 'No fue posible extender la vigencia del QR.',
      );
    }
  }
}