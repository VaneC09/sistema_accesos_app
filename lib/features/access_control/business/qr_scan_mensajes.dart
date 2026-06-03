// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_scan_mensajes.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : UX copy for QR scan results.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../data/access_model.dart';

class QrScanMensajes {
  QrScanMensajes._();

  /// Main title when access was granted.
  static String tituloExito(QrScanResultModel resultado) {
    final api = resultado.mensajeRegistro?.trim();
    if (api != null && api.isNotEmpty) return api;

    final accion = resultado.accionRegistrada.toLowerCase();
    final esSalida = accion == 'salida';

    if (resultado.esEvento) {
      return esSalida
          ? 'Salida del evento registrada correctamente'
          : 'Entrada del evento registrada correctamente';
    }

    if (resultado.esConsulta) {
      return esSalida
          ? 'Salida de consulta registrada correctamente'
          : 'Entrada de consulta registrada correctamente';
    }

    return esSalida ? AppStrings.exitoSalida : AppStrings.exitoEntrada;
  }

  /// Subtitle below title (access allowed / event detail).
  static String? subtituloExito(QrScanResultModel resultado) {
    if (!resultado.accesoConcedido) return null;

    if (resultado.esEvento) {
      final accion = resultado.accionRegistrada.toLowerCase();
      return accion == 'salida'
          ? 'Evento grupal — salida registrada'
          : 'Evento grupal — entrada registrada';
    }

    return AppStrings.accesoPermitido;
  }
}
