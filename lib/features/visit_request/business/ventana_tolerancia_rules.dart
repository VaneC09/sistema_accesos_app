// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : ventana_tolerancia_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit tolerance window rules.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

class VentanaToleranciaRules {
  VentanaToleranciaRules._();

  static DateTime inicioVentana({
    required DateTime fechaEncuentro,
    int toleranciaAntesMinutos = 15,
  }) {
    return fechaEncuentro.subtract(Duration(minutes: toleranciaAntesMinutos));
  }

  static DateTime finVentana({
    required DateTime fechaEncuentro,
    int toleranciaDespuesMinutos = 15,
  }) {
    return fechaEncuentro.add(Duration(minutes: toleranciaDespuesMinutos));
  }

  /// Current visit on Home: only after tolerance-before window started.
  static bool visitaActualVisible({
    required DateTime fechaEncuentro,
    int toleranciaAntesMinutos = 15,
    int toleranciaDespuesMinutos = 15,
    DateTime? ahora,
  }) {
    final ref = (ahora ?? DateTime.now()).toLocal();
    final encuentro = fechaEncuentro.toLocal();

    if (!_mismoDia(ref, encuentro)) return false;

    final inicio = inicioVentana(
      fechaEncuentro: encuentro,
      toleranciaAntesMinutos: toleranciaAntesMinutos,
    );
    final fin = finVentana(
      fechaEncuentro: encuentro,
      toleranciaDespuesMinutos: toleranciaDespuesMinutos,
    );

    return !ref.isBefore(inicio) && !ref.isAfter(fin);
  }

  /// May show on Home: within window or active flow (campus/meeting).
  static bool enVentanaAcceso({
    required DateTime? fechaEncuentro,
    int toleranciaAntesMinutos = 15,
    int toleranciaDespuesMinutos = 15,
    bool tieneEntradaCampus = false,
    bool flujoAvanzado = false,
    bool puedeConfirmarLlegada = false,
    bool puedeConfirmarSalida = false,
    DateTime? ahora,
  }) {
    if (puedeConfirmarLlegada || puedeConfirmarSalida) return true;
    if (tieneEntradaCampus) return true;
    if (flujoAvanzado) return true;

    if (fechaEncuentro == null) return false;

    return visitaActualVisible(
      fechaEncuentro: fechaEncuentro,
      toleranciaAntesMinutos: toleranciaAntesMinutos,
      toleranciaDespuesMinutos: toleranciaDespuesMinutos,
      ahora: ahora,
    );
  }

  static bool antesDeVentana({
    required DateTime fechaEncuentro,
    int toleranciaAntesMinutos = 15,
    DateTime? ahora,
  }) {
    final ref = (ahora ?? DateTime.now()).toLocal();
    final encuentro = fechaEncuentro.toLocal();
    if (!_mismoDia(ref, encuentro)) return false;

    final inicio = inicioVentana(
      fechaEncuentro: encuentro,
      toleranciaAntesMinutos: toleranciaAntesMinutos,
    );
    return ref.isBefore(inicio);
  }

  static bool _mismoDia(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
