// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_generation_repository.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR generation repository.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'qr_generation_datasource.dart';
import 'qr_generation_model.dart';

class QrGenerationRepository {
  final QrGenerationDatasource _datasource;
  static const String _modulo = 'QR_GENERATION_REPOSITORY';

  QrGenerationRepository({QrGenerationDatasource? datasource})
      : _datasource = datasource ?? QrGenerationDatasource();

  Future<List<QrGenerationModel>> obtenerQrSolicitud(
      int idSolicitud,
      ) async {
    try {
      return await _datasource.obtenerQrSolicitud(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener QR: $e');
      throw const ServerException(
        mensaje: 'No fue posible obtener el QR. Intente nuevamente',
      );
    }
  }

  Future<void> enviarQr(int idSolicitud) async {
    try {
      await _datasource.enviarQr(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al enviar QR: $e');
      throw const ServerException(
        mensaje: 'No fue posible enviar el pase. Intente más tarde.',
      );
    }
  }

  Future<void> reenviarQr(int idSolicitud) async {
    try {
      await _datasource.reenviarQr(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al reenviar QR: $e');
      throw const ServerException(
        mensaje: 'No fue posible reenviar el pase. Intente más tarde.',
      );
    }
  }
}