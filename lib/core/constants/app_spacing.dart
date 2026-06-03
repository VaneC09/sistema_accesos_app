// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_spacing.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Atomic 8pt spacing scale (MPF-OMEGA-05 §7.1).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

/// Atomic spacing scale (8dp base) per MPF-OMEGA-05 §7.1.
class AppSpacing {
  AppSpacing._();

  static const double spaceXs = 8.0;
  static const double spaceSm = 16.0;
  static const double spaceMd = 24.0;
  static const double spaceLg = 32.0;
  static const double spaceXl = 40.0;
  static const double spaceXxl = 48.0;

  /// Legacy aliases mapped to the institutional scale.
  static const double xs = spaceXs;
  static const double sm = spaceSm;
  static const double md = spaceMd;
  static const double lg = spaceLg;
  static const double xl = spaceXl;
  static const double xxl = spaceXxl;

  /// Minimum horizontal screen padding — §7.1.9.
  static const double paddingPantalla = spaceSm;

  /// Vertical gap between form fields — §7.1.5.
  static const double separacionCampos = spaceMd;

  /// Gap between form sections.
  static const double separacionSecciones = spaceLg;

  /// Gap between form body and action buttons.
  static const double separacionAntesAcciones = spaceLg;

  /// Extra padding at scroll end (virtual keyboard).
  static const double paddingFinalFormulario = spaceSm;

  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusPill = 20.0;

  static const double alturaBoton = 52.0;
  static const double alturaInput = 48.0;
  static const double alturaAppBar = 56.0;
  static const double alturaTarjeta = 80.0;
  static const double alturaFilaTabla = 56.0;
  static const double alturaEncabezadoTabla = 48.0;

  static const double iconoSmall = 20.0;
  static const double iconoMedium = 24.0;
  static const double iconoLarge = 48.0;

  static const double minTactil = 48.0;

  static const double separacionTarjetas = spaceXs;

  static const double anchoNavigationRail = 72.0;
}
