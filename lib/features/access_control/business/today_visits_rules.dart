// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : today_visits_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Today visits list business rules.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/business/access_flow_states.dart';
import '../data/access_model.dart';

class TodayVisitsRules {
  TodayVisitsRules._();

  /// Ascending by scheduled time; hides no-show only on guard UI.
  static List<VisitaHoyModel> filtrarYOrdenar(List<VisitaHoyModel> visitas) {
    final ahora = DateTime.now();
    final visibles = visitas.where((v) => !_esNoShowOculto(v, ahora)).toList();

    visibles.sort((a, b) => a.horaVisita.compareTo(b.horaVisita));
    return visibles;
  }

  /// Past scheduled time without entry; hides authorized without check-in only.
  static bool _esNoShowOculto(VisitaHoyModel visita, DateTime ahora) {
    if (visita.idEstadoSolicitud != AccessFlowStates.autorizada) {
      return false;
    }
    if (visita.entradaRegistrada) return false;
    return ahora.isAfter(visita.horaVisita);
  }
}
