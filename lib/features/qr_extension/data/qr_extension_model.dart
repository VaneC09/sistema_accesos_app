// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_extension_model.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR extension data models.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

class QrExtensionModel {
  final int idSolicitud;
  final String folio;
  final DateTime nuevaVigencia;
  final int minutosExtendidos;
  final DateTime fechaExtension;

  const QrExtensionModel({
    required this.idSolicitud,
    required this.folio,
    required this.nuevaVigencia,
    required this.minutosExtendidos,
    required this.fechaExtension,
  });

  factory QrExtensionModel.fromJson(Map<String, dynamic> json) {
    return QrExtensionModel(
      idSolicitud: json['id_solicitud'] as int? ?? 0,
      folio: json['folio'] as String? ?? '',
      nuevaVigencia: DateTime.parse(
        json['nueva_vigencia'] as String? ??
            DateTime.now().toIso8601String(),
      ),
      minutosExtendidos: json['minutos_extendidos'] as int? ?? 15,
      fechaExtension: DateTime.parse(
        json['fecha_extension'] as String? ??
            DateTime.now().toIso8601String(),
      ),
    );
  }
}