// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : access_registration_handler.dart
// Módulo    : features/access_control/business
// Descripción: Recuperación del registro de acceso cuando /escanear valida
//              pero falla al persistir (motivo_rechazo de error interno).
// =============================================================================

import '../../../core/errors/app_logger.dart';
import '../data/access_model.dart';

class AccessRegistrationHandler {
  AccessRegistrationHandler._();

  static const String _modulo = 'ACCESS_REGISTRATION';

  /// Extrae los 8 caracteres alfanuméricos del código VIS-XXXX-XXXX.
  static String extraerCodigoNumerico(String codigo) {
    final limpio = codigo.trim().toUpperCase();
    final match = RegExp(r'^VIS-([A-Z0-9]{4})-([A-Z0-9]{4})$').firstMatch(limpio);
    if (match != null) {
      return '${match.group(1)}${match.group(2)}';
    }
    return limpio.replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  /// El backend ya resolvió id_qr y datos del visitante; solo falló el guardado.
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
