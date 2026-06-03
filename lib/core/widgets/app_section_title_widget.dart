// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_section_title_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Form section heading — typographic level 2 (§7.1.5).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_spacing.dart';
import '../theme/app_typography.dart';

/// Section title inside forms (typographic level 2).
class AppSectionTitleWidget extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  const AppSectionTitleWidget({
    super.key,
    required this.titulo,
    this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spaceXs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: AppTypography.encabezadoSeccion(context),
          ),
          if (subtitulo != null) ...[
            const SizedBox(height: AppSpacing.spaceXs),
            Text(
              subtitulo!,
              style: AppTypography.cuerpo(context),
            ),
          ],
        ],
      ),
    );
  }
}
