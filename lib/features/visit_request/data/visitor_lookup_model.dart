// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitor_lookup_model.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor lookup API models.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/utils/json_compat.dart';

class VisitorLookupModel {
  final bool existe;
  final String nombre;
  final String apellidos;
  final String correo;
  final bool enListaExclusion;

  const VisitorLookupModel({
    required this.existe,
    this.nombre = '',
    this.apellidos = '',
    this.correo = '',
    this.enListaExclusion = false,
  });

  factory VisitorLookupModel.fromJson(Map<String, dynamic> json) {
    return VisitorLookupModel(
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
