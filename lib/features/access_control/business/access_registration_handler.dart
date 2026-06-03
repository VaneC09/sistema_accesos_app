// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : access_registration_handler.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Recovery when scan validates but save fails.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_logger.dart';
import '../data/access_model.dart';

class AccessRegistrationHandler {
  AccessRegistrationHandler._();

  static const String _modulo = 'ACCESS_REGISTRATION';

  /// Extracts 8 alphanumeric chars from VIS-XXXX-XXXX code.
  static String extraerCodigoNumerico(String codigo) {
    final limpio = codigo.trim().toUpperCase();
    final match = RegExp(r'^VIS-([A-Z0-9]{4})-([A-Z0-9]{4})$').firstMatch(limpio);
    if (match != null) {
      return '${match.group(1)}${match.group(2)}';
    }
    return limpio.replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  /// Backend already resolved id_qr and visitor data; only persist failed.
  static bool esFalloRegistroInterno(QrScanResultModel resultado) {
    if (resultado.accesoConcedido || resultado.idQr <= 0) {
      return false;
    }
    final motivo = (resultado.motivoRechazo ?? '').toLowerCase();
    return motivo.contains('error interno') &&
        motivo.contains('registrar');
  }

  static bool puedeRecuperarRegistro(QrScanResultModel resultado) {
    if (!esFalloRegistroInterno(resultado)) return false;
    final accion = resultado.accionDisponible.toLowerCase();
    return accion == 'entrada' || accion == 'salida';
  }

  static void logFalloEscanear(QrScanResultModel resultado) {
    AppLogger.warning(
      _modulo,
      'Validación OK (id_qr=${resultado.idQr}, acción=${resultado.accionDisponible}) '
      'pero registro en /escanear falló: ${resultado.motivoRechazo}',
    );
  }

  static void logRecuperacionExitosa(String accion, int idQr) {
    AppLogger.info(
      _modulo,
      'Registro completado vía /vigilante/$accion — id_qr: $idQr',
    );
  }

  static void logRecuperacionFallida(Object error) {
    AppLogger.error(
      _modulo,
      'No se pudo completar el registro tras fallo en /escanear: $error',
    );
  }
}
