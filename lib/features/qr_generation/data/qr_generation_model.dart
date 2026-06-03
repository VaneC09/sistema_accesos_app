// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_generation_model.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR generation data models.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class QrGenerationModel {
  final int idSolicitud;
  final String folio;
  final String codigoQr;
  final String codigoNumerico;
  final String nombreVisitante;
  final String correoVisitante;
  final String nombreAnfitrion;
  final String lugarDestino;
  final DateTime fechaVisita;
  final DateTime vigenciaInicio;
  final DateTime vigenciaFin;
  final String estado;
  final int reenvios;
  final int maxReenvios;

  const QrGenerationModel({
    required this.idSolicitud,
    required this.folio,
    required this.codigoQr,
    required this.codigoNumerico,
    required this.nombreVisitante,
    required this.correoVisitante,
    required this.nombreAnfitrion,
    required this.lugarDestino,
    required this.fechaVisita,
    required this.vigenciaInicio,
    required this.vigenciaFin,
    required this.estado,
    required this.reenvios,
    required this.maxReenvios,
  });

  bool get puedeReenviar => reenvios < maxReenvios;
  bool get estaVigente => DateTime.now().isBefore(vigenciaFin);

  factory QrGenerationModel.fromJson(Map<String, dynamic> json) {
    final codigoNumerico = json['codigo_numerico']?.toString() ??
        json['codigo_qr']?.toString() ??
        '00000000';

    return QrGenerationModel(
      idSolicitud: _toInt(json['id_solicitud']),
      folio: json['folio']?.toString() ?? '',
      codigoQr: json['codigo_qr']?.toString() ?? codigoNumerico,
      codigoNumerico: codigoNumerico,
      nombreVisitante: json['nombre_visitante'] as String? ?? '',
      correoVisitante: json['correo_visitante'] as String? ?? '',
      nombreAnfitrion: json['nombre_anfitrion'] as String? ?? '',
      lugarDestino: json['lugar_destino'] as String? ?? '',
      fechaVisita: _parseFecha(
        json['fecha_visita'] ?? json['vigencia_inicio'],
      ),
      vigenciaInicio: _parseFecha(json['vigencia_inicio']),
      vigenciaFin: _parseFecha(
        json['vigencia_final'] ?? json['vigencia_fin'],
      ),
      estado: json['estado'] as String? ?? '',
      reenvios: _toInt(json['reenvios'] ?? json['reenvios_qr'] ?? json['envios_qr']),
      maxReenvios: _toInt(json['max_reenvios'], defaultValue: 3),
    );
  }

  static int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? defaultValue;
  }

  static DateTime _parseFecha(dynamic value) {
    if (value == null) return DateTime.now();
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }
}