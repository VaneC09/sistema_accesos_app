// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitante_lookup_model.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor lookup API models.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/utils/json_compat.dart';

class VisitanteLookupModel {
  final bool existe;
  final String nombre;
  final String apellidos;
  final String correo;
  final bool enListaExclusion;

  const VisitanteLookupModel({
    required this.existe,
    this.nombre = '',
    this.apellidos = '',
    this.correo = '',
    this.enListaExclusion = false,
  });

  factory VisitanteLookupModel.fromJson(Map<String, dynamic> json) {
    return VisitanteLookupModel(
      existe: JsonCompat.leerBool(json['existe']),
      nombre: JsonCompat.leerString(json, ['nombre']),
      apellidos: JsonCompat.leerString(json, ['apellidos']),
      correo: JsonCompat.leerString(json, ['correo', 'correo_personal', 'email']),
      enListaExclusion: JsonCompat.leerBool(
        json['en_lista_exclusion'] ?? json['enListaExclusion'],
      ),
    );
  }
}
