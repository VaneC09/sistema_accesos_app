// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consultation_model.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation request model (RF-014).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class ConsultationRequestModel {
  final String nombreVisitante;
  final String apellidosVisitante;
  final String correoVisitante;
  final String lugarDestino;

  const ConsultationRequestModel({
    required this.nombreVisitante,
    required this.apellidosVisitante,
    required this.correoVisitante,
    required this.lugarDestino,
  });

  Map<String, dynamic> toJson() {
    return {
      'nombre_visitante': nombreVisitante,
      'apellidos_visitante': apellidosVisitante,
      'correo_visitante': correoVisitante,
      'lugar_destino': lugarDestino,
    };
  }
}

class ConsultationResponseModel {
  final String folio;
  final String codigoQr;
  final String nombreVisitante;
  final String apellidosVisitante;
  final String nombreCompleto;
  final String correoVisitante;
  final String lugarDestino;
  final bool correoEnviado;
  final String mensaje;

  const ConsultationResponseModel({
    required this.folio,
    required this.codigoQr,
    required this.nombreVisitante,
    required this.apellidosVisitante,
    required this.nombreCompleto,
    required this.correoVisitante,
    required this.lugarDestino,
    required this.correoEnviado,
    required this.mensaje,
  });

  factory ConsultationResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final nombre = data['nombre_visitante']?.toString() ?? '';
    final apellidos = data['apellidos_visitante']?.toString() ?? '';

    return ConsultationResponseModel(
      folio: data['folio']?.toString() ?? '',
      codigoQr: data['codigo_qr']?.toString() ??
          data['codigo_numerico']?.toString() ??
          '',
      nombreVisitante: nombre,
      apellidosVisitante: apellidos,
      nombreCompleto: data['nombre_completo']?.toString() ??
          '$nombre $apellidos'.trim(),
      correoVisitante: data['correo_visitante']?.toString() ?? '',
      lugarDestino: data['lugar_destino']?.toString() ??
          data['lugar_encuentro']?.toString() ??
          '',
      correoEnviado: data['correo_enviado'] == true,
      mensaje: json['message']?.toString() ??
          data['message']?.toString() ??
          'Visita de consulta registrada correctamente.',
    );
  }
}