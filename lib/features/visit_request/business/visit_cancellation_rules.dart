// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_cancellation_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Cancel/delete visit business rules.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../data/visit_request_model.dart';

/// Same rules as `Solicitud::esCancelable()` and web `solicitudes/show.blade.php`.
/// Cancel is allowed in Pendiente/Autorizada even if the QR email was already sent;
/// `POST /solicitudes/{id}/cancelar` sends `SolicitudCanceladaMail` to each visitor.
class VisitCancellationRules {
  VisitCancellationRules._();

  static const int _estadoPendiente = 1;
  static const int _estadoAutorizada = 2;
  static const int _estadoRechazada = 3;
  static const int _estadoCancelada = 4;
  static const int _estadoFinalizada = 8;

  /// `cancelar` or `eliminar` per API / local rules.
  static String? accionGestion({required VisitRequestModel solicitud}) {
    final api = solicitud.accionGestion?.toLowerCase().trim();
    if (api == 'cancelar') return 'cancelar';
    if (api == 'eliminar' && !puedeCancelar(solicitud: solicitud)) {
      return 'eliminar';
    }

    if (puedeCancelar(solicitud: solicitud)) return 'cancelar';

    if (solicitud.visitaNoRealizada == true) return 'eliminar';

    if (solicitud.puedeEliminar == true) return 'eliminar';
    return null;
  }

  static bool mostrarAccionGestion({required VisitRequestModel solicitud}) {
    return accionGestion(solicitud: solicitud) != null ||
        mensajeVisitaNoRealizada(solicitud: solicitud) != null;
  }

  static bool esEliminar({required VisitRequestModel solicitud}) =>
      accionGestion(solicitud: solicitud) == 'eliminar';

  static bool esCancelar({required VisitRequestModel solicitud}) =>
      accionGestion(solicitud: solicitud) == 'cancelar';

  /// Mirrors Laravel `esCancelable()`: states 1 and 2 only.
  /// Does not depend on `reenvios_qr` / QR email already sent.
  static bool puedeCancelar({required VisitRequestModel solicitud}) {
    if (solicitud.idSolicitud == null) return false;
    if (solicitud.visitaNoRealizada == true) return false;

    if (solicitud.puedeCancelar == true) return true;
    if (solicitud.puedeCancelar == false) return false;

    final idBd = solicitud.idEstadoSolicitudBd ?? solicitud.idEstadoSolicitud;

    if (idBd == _estadoCancelada || idBd == _estadoRechazada) {
      return false;
    }

    if (idBd == _estadoPendiente || idBd == _estadoAutorizada) {
      return true;
    }

    return _nombreEstadoPermiteCancelar(solicitud.estado);
  }

  static bool qrEnviado({required VisitRequestModel solicitud}) {
    return solicitud.reenviosQr > 0;
  }

  static bool puedeEliminar({required VisitRequestModel solicitud}) {
    if (puedeCancelar(solicitud: solicitud)) return false;

    if (solicitud.puedeEliminar == true) return true;
    if (solicitud.puedeEliminar == false) return false;

    if ([_estadoRechazada, _estadoCancelada, _estadoFinalizada]
        .contains(solicitud.idEstadoSolicitud)) {
      return true;
    }

    return solicitud.fechaVisitaPasada == true ||
        _fechaEncuentroPasada(solicitud.fechaVisita);
  }

  static String? mensajeVisitaNoRealizada({required VisitRequestModel solicitud}) {
    final api = solicitud.mensajeVisitaNoRealizada?.trim();
    if (api != null && api.isNotEmpty) return api;
    if (solicitud.visitaNoRealizada == true) {
      return 'La visita no se realizó: fue autorizada pero el visitante no ingresó a las instalaciones.';
    }
    return null;
  }

  static String? mensajeNoDisponible({required VisitRequestModel solicitud}) {
    if (esCancelar(solicitud: solicitud) || esEliminar(solicitud: solicitud)) {
      return null;
    }

    final mensajeApi = solicitud.mensajeCancelacionNoDisponible?.trim();
    if (mensajeApi != null && mensajeApi.isNotEmpty) return mensajeApi;

    final estado = solicitud.estado.toLowerCase();
    if (estado.contains('cancel') ||
        estado.contains('rechaz') ||
        estado.contains('finaliz')) {
      return null;
    }

    return 'Esta solicitud no puede cancelarse en su estado actual.';
  }

  static bool _nombreEstadoPermiteCancelar(String estado) {
    final e = estado.toLowerCase().trim();
    return e.contains('pendiente') ||
        e == 'autorizada' ||
        e.startsWith('autoriz');
  }

  static bool _fechaEncuentroPasada(DateTime fecha) {
    return DateTime.now().isAfter(fecha);
  }
}
