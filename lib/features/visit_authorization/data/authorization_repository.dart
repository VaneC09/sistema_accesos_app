// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : authorization_repository.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Authorization repository.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'authorization_datasource.dart';
import 'authorization_model.dart';

class AuthorizationRepository {
  final AuthorizationDatasource _datasource;
  static const String _modulo = 'AUTHORIZATION_REPOSITORY';

  AuthorizationRepository({AuthorizationDatasource? datasource})
      : _datasource = datasource ?? AuthorizationDatasource();

  Future<List<AuthorizationModel>> obtenerPendientes() async {
    try {
      return await _datasource.obtenerPendientes();
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener pendientes: $e');
      throw const ServerException(
        mensaje: 'No fue posible obtener las solicitudes. Intente nuevamente',
      );
    }
  }

  Future<AuthorizationModel> obtenerDetalle(int idSolicitud) async {
    try {
      return await _datasource.obtenerDetalle(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener detalle: $e');
      throw const ServerException(
        mensaje: 'No fue posible obtener el detalle. Intente nuevamente',
      );
    }
  }

  Future<void> autorizar(int idSolicitud) async {
    try {
      await _datasource.autorizar(idSolicitud);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al autorizar: $e');
      throw const ServerException(
        mensaje: 'No fue posible autorizar la solicitud. Intente nuevamente',
      );
    }
  }

  Future<void> rechazar(int idSolicitud, String motivo) async {
    try {
      await _datasource.rechazar(idSolicitud, motivo);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al rechazar: $e');
      throw const ServerException(
        mensaje: 'No fue posible rechazar la solicitud. Intente nuevamente',
      );
    }
  }
}