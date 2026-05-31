// =============================================================================
// Reglas de negocio — envío de QR al visitante (solicitante)
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';

class QrEnvioVisitaRules {
  QrEnvioVisitaRules._();

  static const Set<int> _estadosEnvioQr = {
    FlujoAccesoEstados.autorizada,
    FlujoAccesoEstados.enInstitucion,
    FlujoAccesoEstados.enEncuentro,
    FlujoAccesoEstados.enTransitoSalida,
  };

  static DateTime _soloDiaLocal(DateTime fecha) {
    final local = fecha.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// true si el día del encuentro ya pasó (comparación por calendario local).
  static bool diaEncuentroPasado(
    DateTime fechaVisita, [
    DateTime? referencia,
  ]) {
    final hoy = _soloDiaLocal(referencia ?? DateTime.now());
    final diaVisita = _soloDiaLocal(fechaVisita);
    return diaVisita.isBefore(hoy);
  }

  /// Muestra la sección de envío QR: visita vigente en el día y estado permitido.
  static bool puedeMostrarEnvioQr({
    required int idEstadoSolicitud,
    required String estado,
    required DateTime fechaVisita,
  }) {
    final id = idEstadoSolicitud > 0
        ? idEstadoSolicitud
        : (FlujoAccesoEstados.resolverIdEstado(estadoNombre: estado) ?? 0);

    if (!_estadosEnvioQr.contains(id)) return false;
    return !diaEncuentroPasado(fechaVisita);
  }
}
