// =============================================================================
// Reglas de confirmación del solicitante (llegada / salida de encuentro).
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../data/confirmation_model.dart';

class VisitConfirmationRules {
  VisitConfirmationRules._();

  /// Entrada al campus registrada y aún no confirma llegada al encuentro.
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

  /// Llegada al encuentro registrada y aún no confirma salida hacia campus.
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
