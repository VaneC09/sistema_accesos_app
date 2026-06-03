// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitas_hoy_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Today visits list business rules.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../data/access_model.dart';

class VisitasHoyRules {
  VisitasHoyRules._();

  /// Ascending by scheduled time; hides no-show only on guard UI.
  static List<VisitaHoyModel> filtrarYOrdenar(List<VisitaHoyModel> visitas) {
    final ahora = DateTime.now();
    final visibles = visitas.where((v) => !_esNoShowOculto(v, ahora)).toList();

    visibles.sort((a, b) => a.horaVisita.compareTo(b.horaVisita));
    return visibles;
  }

  /// Past scheduled time without entry; hides authorized without check-in only.
  static bool _esNoShowOculto(VisitaHoyModel visita, DateTime ahora) {
    if (visita.idEstadoSolicitud != FlujoAccesoEstados.autorizada) {
      return false;
    }
    if (visita.entradaRegistrada) return false;
    return ahora.isAfter(visita.horaVisita);
  }
}
