// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_semantic_colors.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Action/state color mapping (MPF §7.6.1–§7.6.2).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | Semantic palette for views
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Foreground/background pair for badges, chips, and highlights.
class SemanticColorPair {
  final Color background;
  final Color foreground;

  const SemanticColorPair({
    required this.background,
    required this.foreground,
  });
}

/// Maps business states and actions to institutional tokens.
class AppSemanticColors {
  AppSemanticColors._();

  /// Text/icons on Primary Coral buttons and app bars.
  static const Color onPrimary = AppColors.baseSurface;

  /// Visit request / authorization status chip.
  static SemanticColorPair visitStatus(String estado) {
    switch (estado.toLowerCase().trim()) {
      case 'autorizada':
        return SemanticColorPair(
          background: AppColors.successGreen.withValues(alpha: 0.15),
          foreground: AppColors.successGreen,
        );
      case 'pendiente':
        return SemanticColorPair(
          background: AppColors.cloudBlue,
          foreground: AppColors.deepNavy,
        );
      case 'rechazada':
      case 'cancelada':
        return SemanticColorPair(
          background: AppColors.actionRed.withValues(alpha: 0.15),
          foreground: AppColors.actionRed,
        );
      default:
        return SemanticColorPair(
          background: AppColors.headingSky.withValues(alpha: 0.25),
          foreground: AppColors.headingDark,
        );
    }
  }

  /// Indicator stripe on list cards (left bar).
  static Color visitStatusStripe(String estado) {
    switch (estado.toLowerCase().trim()) {
      case 'autorizada':
        return AppColors.successGreen;
      case 'pendiente':
        return AppColors.warningOrange;
      case 'rechazada':
      case 'cancelada':
        return AppColors.actionRed;
      default:
        return AppColors.headingSky;
    }
  }

  /// SnackBar / banner backgrounds (§7.6.1).
  static Color feedbackSuccessBackground() => AppColors.successGreen;

  static Color feedbackErrorBackground() => AppColors.actionRed;

  static Color feedbackInfoBackground() => AppColors.headingSky;

  static Color feedbackWarningBackground() => AppColors.warningOrange;

  /// Table/list row selection (§7.1.4).
  static Color rowSelectionBackground() => AppColors.subtleWarm;

  /// Zebra even row (§7.1.4 tables).
  static Color tableRowAlternate() => AppColors.subtleWarm;
}
