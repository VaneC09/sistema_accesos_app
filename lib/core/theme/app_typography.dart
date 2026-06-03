// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_typography.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Core shared module — App Typography.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';

/// Institutional typography levels (Montserrat / Inter in [AppTheme]).
class AppTypography {
  AppTypography._();

  /// Level 1 — Main titles (H1).
  static TextStyle? tituloPantalla(BuildContext context) =>
      Theme.of(context).textTheme.displayLarge;

  /// Level 2 — Section headings.
  static TextStyle? encabezadoSeccion(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium;

  /// Level 3 — Subtitles and emphasized body.
  static TextStyle? subtitulo(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall;

  /// Level 3 — Body text.
  static TextStyle? cuerpo(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge;

  /// Level 4 — Form labels.
  static TextStyle? etiquetaCampo(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium;

  /// Level 5 — Error and help messages.
  static TextStyle? mensajeError(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall;
}
