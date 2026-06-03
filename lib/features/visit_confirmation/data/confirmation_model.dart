// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : confirmation_model.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit confirmation data models.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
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
  final DateTime? fechaEncuentro;
  final int toleranciaAntesMinutos;
  final int toleranciaDespuesMinutos;
  final DateTime? ventanaAccesoInicio;
  final DateTime? ventanaAccesoFin;
  final bool? puedeConfirmarLlegada;
  final bool? puedeConfirmarSalida;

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
    this.fechaEncuentro,
    this.toleranciaAntesMinutos = 15,
    this.toleranciaDespuesMinutos = 15,
    this.ventanaAccesoInicio,
    this.ventanaAccesoFin,
    this.puedeConfirmarLlegada,
    this.puedeConfirmarSalida,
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
      fechaEncuentro: _parseFecha(
        json['fecha_encuentro'] ?? json['fecha_inicio'],
      ),
      toleranciaAntesMinutos:
          (json['tolerancia_antes'] as num?)?.toInt() ?? 15,
      toleranciaDespuesMinutos:
          (json['tolerancia_despues'] as num?)?.toInt() ?? 15,
      ventanaAccesoInicio: _parseFecha(json['ventana_acceso_inicio']),
      ventanaAccesoFin: _parseFecha(json['ventana_acceso_fin']),
      puedeConfirmarLlegada: _parseBool(
        json['puede_confirmar_llegada'] ?? json['puede_confirmar_llegada_encuentro'],
      ),
      puedeConfirmarSalida: _parseBool(
        json['puede_confirmar_salida'] ?? json['puede_confirmar_salida_encuentro'],
      ),

      // Campo opcional (Entero - Nullable)
      tiempoPermanecinaMinutos: json['tiempo_permanencia_minutos'] as int?,
    );
  }

  static DateTime? _parseFecha(dynamic value) {
    if (value == null) return null;
    final texto = value.toString().trim();
    if (texto.isEmpty) return null;
    return DateTime.tryParse(texto) ??
        DateTime.tryParse(texto.replaceFirst(' ', 'T'));
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value == 1 || value == '1' || value == 'true') return true;
    if (value == 0 || value == '0' || value == 'false') return false;
    return null;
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
      'fecha_encuentro': fechaEncuentro?.toIso8601String(),
    };
  }
}