// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : status_badge_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Status badge — Cloud Blue / state tokens (§7.1.4, §7.6.2).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | Institutional status chip
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_spacing.dart';
import '../theme/app_semantic_colors.dart';

/// Compact status label (tables and cards).
class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final SemanticColorPair colors;

  const StatusBadgeWidget({
    super.key,
    required this.label,
    required this.colors,
  });

  factory StatusBadgeWidget.visitStatus(String estado) {
    return StatusBadgeWidget(
      label: estado,
      colors: AppSemanticColors.visitStatus(estado),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spaceSm,
        vertical: AppSpacing.spaceXs,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        textAlign: TextAlign.end,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: colors.foreground,
        ),
      ),
    );
  }
}
