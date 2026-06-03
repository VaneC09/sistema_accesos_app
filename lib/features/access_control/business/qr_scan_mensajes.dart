// =============================================================================
// Mensajes de resultado al escanear QR (visita, consulta, evento).
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../data/access_model.dart';

class QrScanMensajes {
  QrScanMensajes._();

  /// Título principal cuando el acceso fue concedido.
  static String tituloExito(QrScanResultModel resultado) {
    final api = resultado.mensajeRegistro?.trim();
    if (api != null && api.isNotEmpty) return api;

    final accion = resultado.accionRegistrada.toLowerCase();
    final esSalida = accion == 'salida';

    if (resultado.esEvento) {
      return esSalida
          ? 'Salida del evento registrada'
          : 'Entrada del evento registrada';
    }

    if (resultado.esConsulta) {
      return esSalida
          ? 'Salida de consulta registrada'
          : 'Entrada de consulta registrada';
    }

    return esSalida ? AppStrings.exitoSalida : AppStrings.exitoEntrada;
  }

  /// Subtítulo bajo el título (acceso permitido / detalle evento).
  static String? subtituloExito(QrScanResultModel resultado) {
    if (!resultado.accesoConcedido) return null;

    if (resultado.esEvento) {
      final accion = resultado.accionRegistrada.toLowerCase();
      return accion == 'salida'
          ? 'Evento grupal — salida registrada'
          : 'Evento grupal — entrada registrada';
    }

    if (resultado.esConsulta) {
      final accion = resultado.accionRegistrada.toLowerCase();
      return accion == 'salida'
          ? 'Consulta espontánea — salida registrada'
          : 'Consulta espontánea — entrada registrada';
    }

    return AppStrings.accesoPermitido;
  }
}
