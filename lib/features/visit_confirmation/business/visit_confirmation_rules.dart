// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_confirmation_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit confirmation business rules.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../data/confirmation_model.dart';

class VisitConfirmationRules {
  VisitConfirmationRules._();

  /// Campus entry recorded and meeting arrival not yet confirmed.
  static bool puedeConfirmarLlegada(ConfirmationModel visita) {
    if (visita.horaLlegadaArea != null) return false;

    if (visita.puedeConfirmarLlegada == true) return true;

    if (visita.horaLlegadaCampus != null) return true;

    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id == FlujoAccesoEstados.enInstitucion;
  }

  /// Meeting arrival recorded and campus exit not yet confirmed.
  static bool puedeConfirmarSalida(ConfirmationModel visita) {
    if (visita.horaSalidaArea != null) return false;

    if (visita.puedeConfirmarSalida == true) return true;

    if (visita.horaLlegadaArea != null) return true;

    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id == FlujoAccesoEstados.enEncuentro;
  }

  static bool visitaEnCurso(ConfirmationModel visita) {
    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id != null && FlujoAccesoEstados.estadosEnCurso.contains(id);
  }
}
