// =============================================================================
// Resuelve la visita actual del solicitante (API activas + fallback solicitudes)
// =============================================================================

import '../../../core/errors/app_logger.dart';
import '../../visit_confirmation/business/visit_confirmation_rules.dart';
import '../../visit_confirmation/data/confirmation_model.dart';
import '../../visit_confirmation/data/confirmation_repository.dart';
import '../data/visit_request_model.dart';
import '../data/visit_request_repository.dart';

class VisitaActualResolver {
  static const String _modulo = 'VISITA_ACTUAL_RESOLVER';

  final ConfirmationRepository _confirmationRepository;
  final VisitRequestRepository _solicitudRepository;

  VisitaActualResolver({
    ConfirmationRepository? confirmationRepository,
    VisitRequestRepository? solicitudRepository,
  })  : _confirmationRepository =
            confirmationRepository ?? ConfirmationRepository(),
        _solicitudRepository =
            solicitudRepository ?? VisitRequestRepository();

  Future<ConfirmationModel?> resolver() async {
    try {
      final activas = await _confirmationRepository.obtenerVisitasActivas();
      final desdeActivas = _elegirMejorActiva(activas);
      if (desdeActivas != null) {
        AppLogger.info(_modulo, 'Visita actual desde /visitas/activas');
        return desdeActivas;
      }
    } catch (e) {
      AppLogger.warning(_modulo, 'Fallo /visitas/activas: $e');
    }

    return _desdeMisSolicitudes();
  }

  ConfirmationModel? _elegirMejorActiva(List<ConfirmationModel> activas) {
    if (activas.isEmpty) return null;

    final enCurso =
        activas.where(VisitConfirmationRules.visitaEnCurso).toList();
    if (enCurso.isEmpty) return null;

    for (final v in enCurso) {
      if (VisitConfirmationRules.puedeConfirmarLlegada(v) ||
          VisitConfirmationRules.puedeConfirmarSalida(v)) {
        return v;
      }
    }

    return enCurso.first;
  }

  Future<ConfirmationModel?> _desdeMisSolicitudes() async {
    final solicitudes = await _solicitudRepository.obtenerMisSolicitudes();

    final candidatas = solicitudes.where(_esCandidataVisitaActual).toList();

    if (candidatas.isEmpty) return null;

    candidatas.sort((a, b) => a.fechaVisita.compareTo(b.fechaVisita));

    final solicitud = candidatas.first;
    final base = _mapearDesdeSolicitud(solicitud);

    try {
      final activas = await _confirmationRepository.obtenerVisitasActivas();
      for (final activa in activas) {
        if (activa.idSolicitud == base.idSolicitud) {
          AppLogger.info(_modulo, 'Visita actual desde mis solicitudes + activas');
          return activa;
        }
      }
    } catch (_) {}

    try {
      final detalle =
          await _solicitudRepository.obtenerDetalle(solicitud.idSolicitud!);
      if (detalle.horaLlegadaArea != null || detalle.horaSalidaArea != null) {
        AppLogger.info(_modulo, 'Visita actual con horas desde detalle');
        return ConfirmationModel(
          idSolicitud: base.idSolicitud,
          folio: base.folio,
          nombreVisitante: base.nombreVisitante,
          lugarDestino: base.lugarDestino,
          estado: detalle.estado,
          idEstadoSolicitud: detalle.idEstadoSolicitud,
          horaLlegadaArea: detalle.horaLlegadaArea,
          horaSalidaArea: detalle.horaSalidaArea,
          horaLlegadaCampus: base.horaLlegadaCampus,
          horaSalidaCampus: base.horaSalidaCampus,
        );
      }
    } catch (_) {}

    AppLogger.info(_modulo, 'Visita actual desde mis solicitudes');
    return base;
  }

  bool _esCandidataVisitaActual(VisitRequestModel s) {
    if (s.idSolicitud == null) return false;
    if (!_esMismaFecha(s.fechaVisita, DateTime.now())) return false;

    final estado = s.estado.toLowerCase().trim();
    if (estado == 'autorizada') return true;

    return estado.contains('instituci') ||
        estado.contains('encuentro') ||
        estado.contains('tránsito') ||
        estado.contains('transito');
  }

  bool _esMismaFecha(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  ConfirmationModel _mapearDesdeSolicitud(VisitRequestModel s) {
    final visitante = s.visitantes.isNotEmpty ? s.visitantes.first : null;
    final nombre = visitante != null
        ? '${visitante.nombre} ${visitante.apellidos}'.trim()
        : 'Visitante';

    return ConfirmationModel(
      idSolicitud: s.idSolicitud!,
      folio: s.folio ?? '',
      nombreVisitante: nombre.isEmpty ? 'Visitante' : nombre,
      lugarDestino: s.lugarDestino,
      estado: s.estado,
      idEstadoSolicitud: s.idEstadoSolicitud,
      horaLlegadaArea: s.horaLlegadaArea,
      horaSalidaArea: s.horaSalidaArea,
    );
  }
}
