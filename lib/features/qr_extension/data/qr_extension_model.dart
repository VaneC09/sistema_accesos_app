// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_extension_model.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR extension data models.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/utils/json_compat.dart';

class QrExtensionModel {
  final int minutosExtra;
  final int extendidos;

  const QrExtensionModel({
    required this.minutosExtra,
    required this.extendidos,
  });

  factory QrExtensionModel.fromJson(
    Map<String, dynamic> json, {
    int idSolicitudFallback = 0,
  }) {
    final data = json.containsKey('data') && json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    return QrExtensionModel(
      minutosExtra: JsonCompat.leerInt(
        data['minutos_extra'],
        porDefecto: 30,
      ),
      extendidos: JsonCompat.leerInt(
        data['extendidos'],
        porDefecto: 0,
      ),
    );
  }
}
