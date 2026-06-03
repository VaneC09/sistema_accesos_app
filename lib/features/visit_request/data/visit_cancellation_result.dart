// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_cancellation_result.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Cancel request API result DTO.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class VisitCancellationResult {
  final String mensajeApi;
  final int correosEnviados;
  final int visitantesTotal;

  const VisitCancellationResult({
    required this.mensajeApi,
    required this.correosEnviados,
    required this.visitantesTotal,
  });

  bool get correoCancelacionEnviado => correosEnviados > 0;

  /// Message for SnackBar / dialog shown to the requester.
  String get mensajeParaUsuario {
    if (correosEnviados > 0) {
      if (correosEnviados == 1) {
        return 'Solicitud cancelada correctamente. Se envió el correo de cancelación al visitante.';
      }
      return 'Solicitud cancelada correctamente. Se notificó a los visitantes por correo.';
    }
    if (visitantesTotal > 0) {
      return 'Solicitud cancelada, pero no se pudo enviar el correo de cancelación '
          '(revise el correo del visitante en el sistema).';
    }
    final api = mensajeApi.trim();
    if (api.isNotEmpty) return api;
    return 'Solicitud cancelada correctamente.';
  }

  bool get esExitoConCorreo => correoCancelacionEnviado;
}
