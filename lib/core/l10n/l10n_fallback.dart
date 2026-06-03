// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : l10n_fallback.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Spanish fallback strings without BuildContext.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

/// Spanish strings for layers without [BuildContext] (ViewModel/BLoC).
/// Must match `lib/l10n/app_es.arb`.
class L10nFallback {
  L10nFallback._();

  static const errorNetworkTitle = 'Sin conexión a Internet';
  static const errorNetworkDetail = 'Revisa tu red y vuelve a intentarlo';
  static const errorTimeoutTitle = 'La solicitud tardó demasiado';
  static const errorTimeoutDetail = 'Verifica tu conexión y reintenta';
  static const errorSessionTitle = 'Tu sesión ha expirado';
  static const errorSessionDetail = 'Inicia sesión de nuevo para continuar';
  static const errorForbiddenTitle = 'No tienes acceso a esta sección';
  static const errorForbiddenDetail =
      'Contacta al administrador si crees que es un error';
  static const errorValidationTitle = 'Revisa los datos ingresados';
  static const errorValidationDetail = 'Algunos campos no son válidos';
  static const errorServerTitle = 'Algo salió mal';
  static const errorServerDetail = 'Intenta más tarde o contacta soporte';
  static const errorGenericTitle = 'No se pudo completar la acción';
  static const errorGenericDetail = 'Intenta nuevamente';
  static const errorExclusionTitle = 'Visitante no permitido';
  static const errorExclusionDetail =
      'Este visitante está en la lista de exclusión. '
      'No puede registrarse ni crear solicitudes de visita.';
}
