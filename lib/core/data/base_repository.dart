// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : base_repository.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Base repository with error mapping.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../errors/app_exceptions.dart';
import '../errors/app_logger.dart';

/// Runs a datasource operation and maps failures to [AppException].
///
/// Data layer: propagates [AppException] from HTTP client.
/// Repository: maps unclassified errors to [ServerException].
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
