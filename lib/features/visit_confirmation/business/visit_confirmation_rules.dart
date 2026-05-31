// =============================================================================
// Reglas de confirmación del solicitante (llegada / salida de encuentro).
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../data/confirmation_model.dart';

class VisitConfirmationRules {
  VisitConfirmationRules._();

  static bool puedeConfirmarLlegada(ConfirmationModel visita) {
    try {
      FlujoAccesoEstados.validarLlegadaEncuentro(
        idEstadoSolicitud: visita.idEstadoSolicitud,
        estadoNombre: visita.estado,
        horaLlegadaCampus: visita.horaLlegadaCampus,
      );
      return visita.horaLlegadaArea == null;
    } catch (_) {
      return false;
    }
  }

  static bool puedeConfirmarSalida(ConfirmationModel visita) {
    try {
      FlujoAccesoEstados.validarSalidaEncuentro(
        idEstadoSolicitud: visita.idEstadoSolicitud,
        estadoNombre: visita.estado,
        horaLlegadaArea: visita.horaLlegadaArea,
      );
      return visita.horaSalidaArea == null;
    } catch (_) {
      return false;
    }
  }

  static bool visitaEnCurso(ConfirmationModel visita) {
    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    return id != null && FlujoAccesoEstados.estadosEnCurso.contains(id);
  }
}
