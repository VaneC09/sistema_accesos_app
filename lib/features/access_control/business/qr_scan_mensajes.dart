// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_scan_mensajes.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : UX copy for QR scan results.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../data/access_model.dart';

class QrScanMensajes {
  QrScanMensajes._();

  /// Main title when access was granted.
  static String tituloExito(QrScanResultModel resultado) {
    final api = resultado.mensajeRegistro?.trim();
    if (api != null && api.isNotEmpty) return api;

    final accion = resultado.accionRegistrada.toLowerCase();
    final esSalida = accion == 'salida';

    if (resultado.esEvento) {
      return esSalida
          ? 'Salida del evento registrada correctamente'
          : 'Entrada del evento registrada correctamente';
    }

    if (resultado.esConsulta) {
      return esSalida
          ? 'Salida de consulta registrada correctamente'
          : 'Entrada de consulta registrada correctamente';
    }

    return esSalida ? AppStrings.exitoSalida : AppStrings.exitoEntrada;
  }

  /// Subtitle below title (access allowed / event detail).
  static String? subtituloExito(QrScanResultModel resultado) {
    if (!resultado.accesoConcedido) return null;

    if (resultado.esEvento) {
      final accion = resultado.accionRegistrada.toLowerCase();
      return accion == 'salida'
          ? 'Evento grupal — salida registrada'
          : 'Evento grupal — entrada registrada';
    }

    return AppStrings.accesoPermitido;
  }

  /// User-facing rejection message (prefers API code, then server text).
  static String motivoRechazo(QrScanResultModel resultado) {
    final codigo = resultado.codigoRechazo;
    final api = resultado.motivoRechazo?.trim() ?? '';
    final apiLower = api.toLowerCase();

    switch (codigo) {
      case QrCodigoRechazo.qrNoEncontrado:
        return 'El código QR no existe en el sistema o fue eliminado.';
      case QrCodigoRechazo.qrCancelado:
        return 'Este QR fue cancelado y ya no es válido para el acceso.';
      case QrCodigoRechazo.exclusionLista:
        if (api.isNotEmpty) return _capitalizarPrimeraLetra(api);
        if (resultado.nombreVisitante.isNotEmpty) {
          return AppStrings.mensajeNoPermitidoExclusion(
            [resultado.nombreVisitante],
          );
        }
        return AppStrings.errorListaExclusion;
      case QrCodigoRechazo.antesVentana:
        return _mensajeAntesVentana(resultado, api);
      case QrCodigoRechazo.despuesVentana:
        return _mensajeDespuesVentana(resultado, api);
      case QrCodigoRechazo.solicitudPendiente:
        return 'La solicitud de visita aún no ha sido autorizada.';
      case QrCodigoRechazo.solicitudRechazada:
        return 'La solicitud de visita fue rechazada por el autorizador.';
      case QrCodigoRechazo.solicitudCancelada:
        return 'La solicitud de visita fue cancelada.';
      case QrCodigoRechazo.solicitudNoAutorizada:
        if (apiLower.contains('entrada activo') ||
            apiLower.contains('registrar salida')) {
          return 'El visitante ya tiene una entrada activa. Escanee de nuevo para registrar salida.';
        }
        if (apiLower.contains('finalizada')) {
          return 'La visita ya fue finalizada.';
        }
        if (api.isNotEmpty) return _capitalizarPrimeraLetra(api);
        return 'La solicitud no está en un estado válido para registrar entrada.';
    }

    return _motivoRechazoHeuristico(resultado, api, apiLower);
  }

  static String _mensajeAntesVentana(QrScanResultModel r, String api) {
    if (apiLowerInicia(api)) return _capitalizarPrimeraLetra(api);
    final desde = r.vigenciaInicio.isNotEmpty
        ? _formatFechaHora(r.vigenciaInicio)
        : null;
    if (desde != null) {
      return 'El acceso aún no está permitido.\nInicia a las $desde hrs.';
    }
    return 'El acceso aún no está permitido. Espere el inicio de la ventana de visita.';
  }

  static String _mensajeDespuesVentana(QrScanResultModel r, String api) {
    if (apiLowerTermino(api)) return _capitalizarPrimeraLetra(api);
    final hasta = r.vigenciaFin.isNotEmpty
        ? _formatFechaHora(r.vigenciaFin)
        : null;
    if (hasta != null) {
      return 'El tiempo de visita ha expirado.\nVigencia hasta: $hasta hrs.';
    }
    return 'El tiempo de visita ha expirado.';
  }

  static bool apiLowerInicia(String api) =>
      api.toLowerCase().contains('inicia a las') ||
      api.toLowerCase().contains('aun no esta permitido');

  static bool apiLowerTermino(String api) =>
      api.toLowerCase().contains('termino a las') ||
      api.toLowerCase().contains('tiempo de visita ha expirado');

  static String _motivoRechazoHeuristico(
    QrScanResultModel resultado,
    String api,
    String apiLower,
  ) {
    if (apiLower.contains('no encontrado') || apiLower.contains('no existe')) {
      return 'El código QR no existe en el sistema o fue eliminado.';
    }
    if (apiLower.contains('lista de exclusion') ||
        apiLower.contains('exclusion')) {
      if (api.isNotEmpty) return _capitalizarPrimeraLetra(api);
      return AppStrings.errorListaExclusion;
    }
    if (apiLower.contains('cancelado')) {
      return 'Este QR fue cancelado y ya no es válido para el acceso.';
    }
    if (apiLower.contains('rechazad')) {
      return 'La solicitud de visita fue rechazada por el autorizador.';
    }
    if (_esAntesDeVigencia(apiLower)) {
      return _mensajeAntesVentana(resultado, api);
    }
    if (_esDespuesDeVigencia(apiLower)) {
      return _mensajeDespuesVentana(resultado, api);
    }
    if (apiLower.contains('pendiente') || apiLower.contains('sin autorizar')) {
      return 'La solicitud de visita aún no ha sido autorizada.';
    }
    if (apiLower.contains('horario') || apiLower.contains('fuera de horario')) {
      return 'El acceso no está permitido fuera del horario autorizado.';
    }
    if (apiLower.contains('aun no es valido') ||
        apiLower.contains('expirado o aun')) {
      return _mensajeLegacyVigencia(resultado, apiLower);
    }
    return api.isNotEmpty ? api : 'Acceso no autorizado.';
  }

  static String _mensajeLegacyVigencia(QrScanResultModel r, String apiLower) {
    try {
      if (r.vigenciaInicio.isNotEmpty) {
        final inicio = DateTime.parse(r.vigenciaInicio).toLocal();
        if (DateTime.now().isBefore(inicio)) {
          return _mensajeAntesVentana(r, r.motivoRechazo ?? '');
        }
      }
      if (r.vigenciaFin.isNotEmpty) {
        final fin = DateTime.parse(r.vigenciaFin).toLocal();
        if (DateTime.now().isAfter(fin)) {
          return _mensajeDespuesVentana(r, r.motivoRechazo ?? '');
        }
      }
    } catch (_) {}
    return apiLower.isNotEmpty ? r.motivoRechazo ?? 'Acceso no autorizado.' : 'Acceso no autorizado.';
  }

  static bool _esAntesDeVigencia(String motivo) {
    return motivo.contains('aun no esta permitido') ||
        motivo.contains('acceso aun no') ||
        motivo.contains('aún no es válido') ||
        motivo.contains('no ha iniciado') ||
        motivo.contains('inicia a las');
  }

  static bool _esDespuesDeVigencia(String motivo) {
    if (motivo.contains('tiempo de visita ha expirado') ||
        motivo.contains('termino a las')) {
      return true;
    }
    if (_esAntesDeVigencia(motivo)) return false;
    return motivo.contains('expirado') ||
        motivo.contains('venció') ||
        motivo.contains('vencido');
  }

  static String _formatFechaHora(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final dia = dt.day.toString().padLeft(2, '0');
      final mes = dt.month.toString().padLeft(2, '0');
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$dia/$mes/${dt.year}  $h:$m';
    } catch (_) {
      return '—';
    }
  }

  static String _capitalizarPrimeraLetra(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return texto;
    return t[0].toUpperCase() + t.substring(1);
  }
}
