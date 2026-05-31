// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : confirmation_model.dart
// Módulo    : features/visit_confirmation/data
// Autor     : Omega Company
// Fecha     : 2026-05-23
// Versión   : 1.0.1
// Descripción: Modelo de confirmación de visita — RF-026, RF-051, RF-052
// =============================================================================

class ConfirmationModel {
  final int idSolicitud;
  final String folio;
  final String nombreVisitante;
  final String lugarDestino;
  final DateTime? horaLlegadaCampus;
  final DateTime? horaLlegadaArea;
  final DateTime? horaSalidaArea;
  final DateTime? horaSalidaCampus;
  final int? tiempoPermanecinaMinutos;
  final String estado;
  final int idEstadoSolicitud;

  const ConfirmationModel({
    required this.idSolicitud,
    required this.folio,
    required this.nombreVisitante,
    required this.lugarDestino,
    this.horaLlegadaCampus,
    this.horaLlegadaArea,
    this.horaSalidaArea,
    this.horaSalidaCampus,
    this.tiempoPermanecinaMinutos,
    required this.estado,
    this.idEstadoSolicitud = 0,
  });

  factory ConfirmationModel.fromJson(Map<String, dynamic> json) {
    return ConfirmationModel(
      // Campos obligatorios (Non-nullable en el modelo, con fallback seguro)
      idSolicitud: json['id_solicitud'] as int? ?? 0,
      folio: json['folio'] as String? ?? '',
      nombreVisitante: json['nombre_visitante'] as String? ?? '',
      lugarDestino: json['lugar_destino'] as String? ?? '',
      estado: json['estado'] as String? ?? '',
      idEstadoSolicitud: (json['id_estado_solicitud'] as num?)?.toInt() ?? 0,

      horaLlegadaCampus: _parseFecha(json['hora_llegada_campus']),
      horaLlegadaArea: _parseFecha(json['hora_llegada_area']),
      horaSalidaArea: _parseFecha(json['hora_salida_area']),
      horaSalidaCampus: _parseFecha(json['hora_salida_campus']),

      // Campo opcional (Entero - Nullable)
      tiempoPermanecinaMinutos: json['tiempo_permanencia_minutos'] as int?,
    );
  }

  static DateTime? _parseFecha(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id_solicitud': idSolicitud,
      'folio': folio,
      'nombre_visitante': nombreVisitante,
      'lugar_destino': lugarDestino,
      'hora_llegada_campus': horaLlegadaCampus?.toIso8601String(),
      'hora_llegada_area': horaLlegadaArea?.toIso8601String(),
      'hora_salida_area': horaSalidaArea?.toIso8601String(),
      'hora_salida_campus': horaSalidaCampus?.toIso8601String(),
      'tiempo_permanencia_minutos': tiempoPermanecinaMinutos,
      'estado': estado,
      'id_estado_solicitud': idEstadoSolicitud,
    };
  }
}