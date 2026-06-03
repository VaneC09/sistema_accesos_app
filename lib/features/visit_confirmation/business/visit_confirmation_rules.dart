// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_confirmation_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit confirmation business rules.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/business/access_flow_states.dart';
import '../data/confirmation_model.dart';

class VisitConfirmationRules {
  VisitConfirmationRules._();

  /// Campus entry recorded and meeting arrival not yet confirmed.
  static bool puedeConfirmarLlegada(ConfirmationModel visita) {
    if (visita.horaLlegadaArea != null) return false;

    if (visita.puedeConfirmarLlegada == true) return true;

    if (visita.horaLlegadaCampus != null) return true;

    final id = AccessFlowStates.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id == AccessFlowStates.enInstitucion;
  }

  /// Meeting arrival recorded and campus exit not yet confirmed.
  static bool puedeConfirmarSalida(ConfirmationModel visita) {
    if (visita.horaSalidaArea != null) return false;

    if (visita.puedeConfirmarSalida == true) return true;

    if (visita.horaLlegadaArea != null) return true;

    final id = AccessFlowStates.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id == AccessFlowStates.enEncuentro;
  }

  static bool visitaEnCurso(ConfirmationModel visita) {
    final id = AccessFlowStates.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id != null && AccessFlowStates.estadosEnCurso.contains(id);
  }
}
