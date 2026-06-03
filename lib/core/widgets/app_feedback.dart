// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_feedback.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Standard floating SnackBar feedback (MPF §7.1.6 / §7.6.1).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | Semantic feedback colors
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_semantic_colors.dart';

/// Standard floating user feedback via SnackBar (MPF §7.1.6).
class AppFeedback {
  AppFeedback._();

  static const Duration _duracion = Duration(seconds: 3);

  static void exito(BuildContext context, String mensaje) {
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppSemanticColors.feedbackSuccessBackground(),
      texto: AppSemanticColors.onPrimary,
    );
  }

  static void error(BuildContext context, String mensaje) {
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppSemanticColors.feedbackErrorBackground(),
      texto: AppSemanticColors.onPrimary,
    );
  }

  static void advertencia(BuildContext context, String mensaje) {
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppSemanticColors.feedbackWarningBackground(),
      texto: AppColors.deepNavy,
    );
  }

  static void informacion(BuildContext context, String mensaje) {
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppSemanticColors.feedbackInfoBackground(),
      texto: AppSemanticColors.onPrimary,
    );
  }

  static void _mostrar(
    BuildContext context, {
    required String mensaje,
    required Color fondo,
    required Color texto,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            mensaje,
            style: TextStyle(color: texto),
          ),
          backgroundColor: fondo,
          behavior: SnackBarBehavior.floating,
          duration: _duracion,
        ),
      );
  }
}
