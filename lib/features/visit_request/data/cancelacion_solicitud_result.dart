// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : cancelacion_solicitud_result.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Cancel request API result DTO.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

// Resultado de POST /solicitudes/{id}/cancelar (alineado con web).

class CancelacionSolicitudResult {
  final String mensajeApi;
  final int correosEnviados;
  final int visitantesTotal;

  /// Legacy API: cancelled without `correos_enviados` in response.
  final bool servidorSinConfirmacionCorreo;

  const CancelacionSolicitudResult({
    required this.mensajeApi,
    required this.correosEnviados,
    required this.visitantesTotal,
    this.servidorSinConfirmacionCorreo = false,
  });

  bool get correoCancelacionEnviado => correosEnviados > 0;

  /// Message for SnackBar / dialog shown to the requester.
  String get mensajeParaUsuario {
    if (servidorSinConfirmacionCorreo) {
      return 'Solicitud cancelada. El servidor no confirmó el correo de cancelación; '
          'actualice gestion-accesos y reinicie la API (como en la web).';
    }
    if (correosEnviados > 0) {
      if (correosEnviados == 1) {
        return 'Solicitud cancelada correctamente. Se envió el correo de cancelación al visitante.';
      }
      return 'Solicitud cancelada correctamente. Se envió el correo de cancelación a '
          '$correosEnviados visitantes.';
    }
    if (visitantesTotal > 0) {
      return 'Solicitud cancelada, pero no se pudo enviar el correo de cancelación '
          '(revise el correo del visitante en el sistema).';
    }
    final api = mensajeApi.trim();
    if (api.isNotEmpty) return api;
    return 'Solicitud cancelada correctamente.';
  }

  bool get esExitoConCorreo =>
      !servidorSinConfirmacionCorreo && correoCancelacionEnviado;
}
