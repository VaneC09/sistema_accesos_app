// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_qr_send_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR send section visibility rules.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/business/access_flow_states.dart';

class VisitQrSendRules {
  VisitQrSendRules._();

  static const Set<int> _estadosEnvioQr = {
    AccessFlowStates.autorizada,
    AccessFlowStates.enInstitucion,
    AccessFlowStates.enEncuentro,
    AccessFlowStates.enTransitoSalida,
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
        : (AccessFlowStates.resolverIdEstado(estadoNombre: estado) ?? 0);

    if (!_estadosEnvioQr.contains(id)) return false;
    return !diaEncuentroPasado(fechaVisita);
  }
}
