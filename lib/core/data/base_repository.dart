// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : base_repository.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Base repository with error mapping.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../errors/app_exceptions.dart';
import '../errors/app_logger.dart';

/// Runs a datasource operation and maps failures to [AppException].
///
/// Data: propaga [AppException] del cliente HTTP.
/// Repository: convierte errores no clasificados en [ServerException].
abstract class BaseRepository {
  const BaseRepository();

  /// Runs [operacion] with logging and domain error mapping.
  Future<T> ejecutar<T>({
    required String modulo,
    required String nombreOperacion,
    required Future<T> Function() operacion,
    required String mensajeFalloUsuario,
  }) async {
    try {
      return await operacion();
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        modulo,
        '$nombreOperacion — ${AppLogger.sanitizar(error.toString())}',
      );
      AppLogger.infoDetalle(
        modulo,
        'Stack: ${AppLogger.sanitizar(stackTrace.toString())}',
      );
      throw ServerException(mensaje: mensajeFalloUsuario);
    }
  }
}
