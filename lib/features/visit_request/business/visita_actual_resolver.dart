// =============================================================================
// Resuelve las visitas del día del solicitante (API activas + solicitudes).
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../../../core/errors/app_logger.dart';
import '../../visit_confirmation/business/visit_confirmation_rules.dart';
import 'ventana_tolerancia_rules.dart';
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

  /// Primera visita de la lista ordenada (la más próxima por ocurrir).
  Future<ConfirmationModel?> resolver() async {
    final lista = await resolverLista();
    return lista.isEmpty ? null : lista.first;
  }

  /// Visitas de hoy relevantes; prioriza las que están por suceder.
  Future<List<ConfirmationModel>> resolverLista() async {
    final porId = <int, ConfirmationModel>{};

    try {
      final activas = await _confirmationRepository.obtenerVisitasActivas();
      for (final v in activas) {
        if (_vigenteParaLista(v)) {
          porId[v.idSolicitud] = v;
        }
      }
      if (porId.isNotEmpty) {
        AppLogger.info(_modulo, 'Visitas desde /visitas/activas: ${porId.length}');
      }
    } catch (e) {
      AppLogger.warning(_modulo, 'Fallo /visitas/activas: $e');
    }

    try {
      final solicitudes = await _solicitudRepository.obtenerMisSolicitudes();
      for (final s in solicitudes.where(_esCandidataHoy)) {
        final id = s.idSolicitud!;
        if (porId.containsKey(id)) continue;
        final mapeada = _mapearDesdeSolicitud(s);
        if (!enVentanaAcceso(mapeada)) continue;
        porId[id] = mapeada;
      }
    } catch (e) {
      AppLogger.warning(_modulo, 'Fallo mis solicitudes: $e');
    }

    final lista = porId.values
        .where((v) => _vigenteParaLista(v) && enVentanaAcceso(v))
        .toList();
    _ordenarPriorizandoProximas(lista);
    return lista;
  }

  /// No mostrar si ya salió de la institución o la visita finalizó.
  static bool _vigenteParaLista(ConfirmationModel v) {
    if (v.horaSalidaCampus != null) return false;

    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: v.idEstadoSolicitud,
      estadoNombre: v.estado,
    );
    if (id == FlujoAccesoEstados.finalizada) return false;

    final encuentro = v.fechaEncuentro;
    if (encuentro == null || !_esMismaFecha(encuentro, DateTime.now())) {
      return false;
    }

    return enVentanaAcceso(v);
  }

  /// Solo visitas dentro de la ventana de acceso (o ya en flujo en campus).
  static bool enVentanaAcceso(ConfirmationModel v) {
    if (VisitConfirmationRules.puedeConfirmarLlegada(v) ||
        VisitConfirmationRules.puedeConfirmarSalida(v)) {
      return true;
    }

    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: v.idEstadoSolicitud,
      estadoNombre: v.estado,
    );
    final flujoAvanzado = id != null &&
        id >= FlujoAccesoEstados.enInstitucion &&
        id <= FlujoAccesoEstados.enTransitoSalida;

    return VentanaToleranciaRules.enVentanaAcceso(
      fechaEncuentro: v.fechaEncuentro,
      toleranciaAntesMinutos: v.toleranciaAntesMinutos,
      toleranciaDespuesMinutos: v.toleranciaDespuesMinutos,
      tieneEntradaCampus: v.horaLlegadaCampus != null,
      flujoAvanzado: flujoAvanzado,
      puedeConfirmarLlegada: v.puedeConfirmarLlegada == true,
      puedeConfirmarSalida: v.puedeConfirmarSalida == true,
    );
  }

  /// Futuras primero (más cercanas), luego en curso, al final las que ya pasaron hoy.
  static void _ordenarPriorizandoProximas(List<ConfirmationModel> visitas) {
    final ahora = DateTime.now();
    visitas.sort((a, b) {
      final fa = a.fechaEncuentro;
      final fb = b.fechaEncuentro;
      if (fa == null && fb == null) return 0;
      if (fa == null) return 1;
      if (fb == null) return -1;

      final ma = fa.toLocal().difference(ahora).inMinutes;
      final mb = fb.toLocal().difference(ahora).inMinutes;

      final aFutura = ma >= 0;
      final bFutura = mb >= 0;
      if (aFutura && !bFutura) return -1;
      if (!aFutura && bFutura) return 1;

      if (aFutura && bFutura) return ma.compareTo(mb);

      return mb.compareTo(ma);
    });
  }

  bool _esCandidataHoy(VisitRequestModel s) {
    if (s.idSolicitud == null) return false;
    if (!_esMismaFecha(s.fechaVisita, DateTime.now())) return false;

    final estado = s.estado.toLowerCase().trim();
    if (estado.contains('finaliz') ||
        estado.contains('cancel') ||
        estado.contains('rechaz') ||
        estado.contains('pendiente')) {
      return false;
    }

    return estado == 'autorizada' ||
        estado.contains('instituci') ||
        estado.contains('encuentro') ||
        estado.contains('tránsito') ||
        estado.contains('transito');
  }

  static bool _esMismaFecha(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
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
      fechaEncuentro: s.fechaVisita,
      toleranciaAntesMinutos: s.toleranciaAntesMinutos,
      toleranciaDespuesMinutos: s.toleranciaDespuesMinutos,
      horaLlegadaCampus: s.horaLlegadaCampus,
      horaLlegadaArea: s.horaLlegadaArea,
      horaSalidaArea: s.horaSalidaArea,
    );
  }
}
