// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_model.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Notification data models.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/utils/json_compat.dart';

enum TipoNotificacion {
  solicitudAutorizada,
  solicitudRechazada,
  solicitudCancelada,
  visitanteIngreso,
  visitanteSalida,
  visitanteLlegadaTarde,
  permanenciaExcedida,
  qrExtendido,
  qrExpiradoTolerancia,
  solicitudExtension,
  extensionTiempoVencido,
  nuevaSolicitudPendiente,
  registroOmitidoSolicitante,
  noRegistroLlegada,
  cierreInstitucionSinSalida,
}

class NotificationModel {
  final String id;
  final TipoNotificacion tipo;
  final String titulo;
  final String mensaje;
  final DateTime fecha;
  final bool leida;
  final int? idSolicitud;
  final String? folio;
  final String? nombreVisitante;

  const NotificationModel({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.fecha,
    this.leida = false,
    this.idSolicitud,
    this.folio,
    this.nombreVisitante,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final tipoTexto    = json['tipo']?.toString()    ?? '';
    final mensajeTexto = json['mensaje']?.toString() ?? '';

    return NotificationModel(
      id: json['id_notificaciones']?.toString() ??
          json['id_notificacion']?.toString()   ??
          json['id']?.toString()                ??
          '',
      tipo:   _parseTipo(tipoTexto),
      titulo: json['titulo']?.toString() ?? _generarTitulo(tipoTexto),
      mensaje: mensajeTexto,
      fecha: DateTime.tryParse(
        json['fecha_creado']?.toString()   ??
            json['fecha_creacion']?.toString() ??
            json['created_at']?.toString()     ??
            json['fecha']?.toString()          ??
            '',
      ) ?? DateTime.now(),
      leida:          _toBool(json['leida']),
      idSolicitud: JsonCompat.leerIntNullable(json['id_solicitud']),
      folio:          json['folio']?.toString(),
      nombreVisitante:json['nombre_visitante']?.toString(),
    );
  }

  static TipoNotificacion _parseTipo(String tipo) {
    switch (tipo.toLowerCase().trim()) {
      case 'autorizada':
      case 'solicitud_autorizada':
        return TipoNotificacion.solicitudAutorizada;

      case 'rechazada':
      case 'rechazado':
      case 'solicitud_rechazada':
        return TipoNotificacion.solicitudRechazada;

      case 'cancelada':
      case 'cancelado':
      case 'solicitud_cancelada':
        return TipoNotificacion.solicitudCancelada;

      case 'entrada':
      case 'visitante_ingreso':
        return TipoNotificacion.visitanteIngreso;

      case 'salida':
      case 'visitante_salida':
        return TipoNotificacion.visitanteSalida;

      case 'pendiente':
        return TipoNotificacion.nuevaSolicitudPendiente;

      case 'encuentro':
        return TipoNotificacion.registroOmitidoSolicitante;

      case 'tolerancia_vencida':
        return TipoNotificacion.qrExpiradoTolerancia;

      case 'visitante_llegada_tarde':
        return TipoNotificacion.visitanteLlegadaTarde;

      case 'permanencia_excedida':
        return TipoNotificacion.permanenciaExcedida;

      case 'qr_extendido':
        return TipoNotificacion.qrExtendido;

      case 'qr_expirado_tolerancia':
        return TipoNotificacion.qrExpiradoTolerancia;

      case 'solicitud_extension':
        return TipoNotificacion.solicitudExtension;

      case 'extension_tiempo_vencido':
        return TipoNotificacion.extensionTiempoVencido;

      case 'registro_omitido_solicitante':
      case 'registro_omitido':
        return TipoNotificacion.registroOmitidoSolicitante;

      case 'no_registro_llegada':
      case 'visita_sin_registro':
        return TipoNotificacion.noRegistroLlegada;

      case 'cierre_institucion':
      case 'cierre_institucion_sin_salida':
        return TipoNotificacion.cierreInstitucionSinSalida;

      default:
        return TipoNotificacion.nuevaSolicitudPendiente;
    }
  }

  static String _generarTitulo(String tipo) {
    switch (tipo.toLowerCase().trim()) {
      case 'autorizada':
      case 'solicitud_autorizada':
        return 'Solicitud autorizada';

      case 'rechazada':
      case 'rechazado':
      case 'solicitud_rechazada':
        return 'Solicitud rechazada';

      case 'cancelada':
      case 'cancelado':
      case 'solicitud_cancelada':
        return 'Solicitud cancelada';

      case 'entrada':
      case 'visitante_ingreso':
        return 'Visitante en institución';

      case 'salida':
      case 'visitante_salida':
        return 'Visitante salió de la institución';

      case 'pendiente':
        return 'Nueva solicitud pendiente';

      case 'encuentro':
        return 'Registro de encuentro';

      case 'visitante_llegada_tarde':
        return 'Llegada fuera de horario';

      case 'permanencia_excedida':
        return 'Permanencia excedida';

      case 'qr_extendido':
        return 'Tiempo de acceso extendido';

      case 'tolerancia_vencida':
      case 'qr_expirado_tolerancia':
        return 'Tolerancia de visita vencida';

      case 'solicitud_extension':
        return 'Solicitud de tiempo extra';

      case 'extension_tiempo_vencido':
        return 'Tiempo de respuesta agotado';

      case 'registro_omitido_solicitante':
      case 'registro_omitido':
        return 'Registro pendiente de confirmar';

      case 'no_registro_llegada':
      case 'visita_sin_registro':
        return 'Visita sin registro de llegada';

      case 'cierre_institucion':
      case 'cierre_institucion_sin_salida':
        return 'Cierre de institución';

      default:
        return 'Nueva notificación';
    }
  }

  // ── Icon and color helpers for UI ────────────────────────────────────────

  /// Representative icon by notification type
  String get iconoNombre {
    switch (tipo) {
      case TipoNotificacion.solicitudAutorizada:
        return 'check_circle';
      case TipoNotificacion.solicitudRechazada:
        return 'cancel';
      case TipoNotificacion.solicitudCancelada:
        return 'remove_circle';
      case TipoNotificacion.visitanteIngreso:
        return 'login';
      case TipoNotificacion.visitanteSalida:
        return 'logout';
      case TipoNotificacion.visitanteLlegadaTarde:
        return 'schedule';
      case TipoNotificacion.permanenciaExcedida:
        return 'timer_off';
      case TipoNotificacion.qrExtendido:
        return 'more_time';
      case TipoNotificacion.qrExpiradoTolerancia:
        return 'warning_amber';
      case TipoNotificacion.solicitudExtension:
        return 'timer';
      case TipoNotificacion.extensionTiempoVencido:
        return 'hourglass_disabled';
      case TipoNotificacion.nuevaSolicitudPendiente:
        return 'notifications';
      case TipoNotificacion.registroOmitidoSolicitante:
        return 'assignment_late';
      case TipoNotificacion.noRegistroLlegada:
        return 'error_outline';
      case TipoNotificacion.cierreInstitucionSinSalida:
        return 'nightlight_round';
    }
  }

  /// Whether it links to request or visit screen (as in Laravel web).
  bool get requiereAccion => idSolicitud != null;

  /// Link label by type (aligned with notificaciones/index.blade.php).
  String get etiquetaAccion {
    switch (tipo) {
      case TipoNotificacion.nuevaSolicitudPendiente:
        return 'Ver solicitudes pendientes';
      case TipoNotificacion.solicitudAutorizada:
        return 'Ver mi solicitud autorizada';
      case TipoNotificacion.solicitudRechazada:
        return 'Ver mi solicitud rechazada';
      case TipoNotificacion.visitanteIngreso:
      case TipoNotificacion.visitanteSalida:
      case TipoNotificacion.registroOmitidoSolicitante:
        return 'Ver detalle de la visita';
      case TipoNotificacion.qrExpiradoTolerancia:
        return 'Ver solicitud vencida';
      case TipoNotificacion.cierreInstitucionSinSalida:
        return 'Ver solicitud';
      default:
        return 'Ver solicitud';
    }
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int)  return value == 1;
    final text = value.toString().toLowerCase().trim();
    return text == '1' || text == 'true' || text == 'si' || text == 'sí';
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int)  return value;
    return int.tryParse(value.toString());
  }

  NotificationModel copyWith({bool? leida}) {
    return NotificationModel(
      id:              id,
      tipo:            tipo,
      titulo:          titulo,
      mensaje:         mensaje,
      fecha:           fecha,
      leida:           leida ?? this.leida,
      idSolicitud:     idSolicitud,
      folio:           folio,
      nombreVisitante: nombreVisitante,
    );
  }
}