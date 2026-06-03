// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : session_state.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Unified security guard session state enum.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/config/app_config.dart';

enum SessionState {
  /// Active session within limits.
  valida,

  /// More than [AppConfig.minutosInactividad] minutes without activity.
  inactividad,

  /// More than [AppConfig.horasJornadaLaboral] hours since start.
  jornadaFinalizada,

  /// No saved session data.
  invalida;

  // ── Helpers ────────────────────────────────────────────────────────────────
  /// true only when session is active.
  bool get esValida => this == SessionState.valida;

  /// Readable message for security guard SnackBar.
  String get mensajeUsuario {
    switch (this) {
      case SessionState.valida:
        return '';
      case SessionState.inactividad:
        return 'Tu sesión se cerró por inactividad '
            '(${AppConfig.minutosInactividad} min). '
            'Vuelve a identificarte.';
      case SessionState.jornadaFinalizada:
        return 'Tu jornada de ${AppConfig.horasJornadaLaboral} h ha '
            'finalizado. Vuelve a identificarte al inicio del siguiente turno.';
      case SessionState.invalida:
        return 'Sesión no encontrada. Vuelve a identificarte.';
    }
  }
}
