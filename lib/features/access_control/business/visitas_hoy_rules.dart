// =============================================================================
// Reglas de negocio — listado visitas del día (vigilante)
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../data/access_model.dart';

class VisitasHoyRules {
  VisitasHoyRules._();

  /// Orden ascendente por hora programada; oculta no-show solo en UI vigilante.
  static List<VisitaHoyModel> filtrarYOrdenar(List<VisitaHoyModel> visitas) {
    final ahora = DateTime.now();
    final visibles = visitas.where((v) => !_esNoShowOculto(v, ahora)).toList();

    visibles.sort((a, b) => a.horaVisita.compareTo(b.horaVisita));
    return visibles;
  }

  /// Pasó la hora programada sin entrada; solo oculta autorizadas sin check-in.
  static bool _esNoShowOculto(VisitaHoyModel visita, DateTime ahora) {
    if (visita.idEstadoSolicitud != FlujoAccesoEstados.autorizada) {
      return false;
    }
    if (visita.entradaRegistrada) return false;
    return ahora.isAfter(visita.horaVisita);
  }
}
