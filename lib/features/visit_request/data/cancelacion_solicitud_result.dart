// Resultado de POST /solicitudes/{id}/cancelar (alineado con web).

class CancelacionSolicitudResult {
  final String mensajeApi;
  final int correosEnviados;
  final int visitantesTotal;

  /// API antigua: canceló sin `correos_enviados` en la respuesta.
  final bool servidorSinConfirmacionCorreo;

  const CancelacionSolicitudResult({
    required this.mensajeApi,
    required this.correosEnviados,
    required this.visitantesTotal,
    this.servidorSinConfirmacionCorreo = false,
  });

  bool get correoCancelacionEnviado => correosEnviados > 0;

  /// Mensaje para SnackBar / diálogo al solicitante.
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
