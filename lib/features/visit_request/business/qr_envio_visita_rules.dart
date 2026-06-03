// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_envio_visita_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR send section visibility rules.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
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

  /// true if meeting day has passed (local calendar comparison).
  static bool diaEncuentroPasado(
    DateTime fechaVisita, [
    DateTime? referencia,
  ]) {
    final hoy = _soloDiaLocal(referencia ?? DateTime.now());
    final diaVisita = _soloDiaLocal(fechaVisita);
    return diaVisita.isBefore(hoy);
  }

  /// Shows QR send section: visit valid today and allowed status.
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
