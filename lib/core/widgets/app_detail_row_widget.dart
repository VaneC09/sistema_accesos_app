// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_detail_row_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Label-value detail row without horizontal overflow.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Label-value row for detail screens (prevents horizontal overflow).
class AppDetailRowWidget extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final int? maxLinesValor;

  const AppDetailRowWidget({
    super.key,
    required this.icono,
    required this.titulo,
    required this.valor,
    this.maxLinesValor,
  });

  @override
  Widget build(BuildContext context) {
    final texto = valor.trim().isEmpty ? 'Sin información' : valor.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.separacionCampos),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            size: AppSpacing.iconoSmall,
            color: AppColors.steelBlue,
          ),
          const SizedBox(width: AppSpacing.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.neutralGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.spaceXs),
                Text(
                  texto,
                  maxLines: maxLinesValor,
                  overflow:
                      maxLinesValor != null ? TextOverflow.ellipsis : null,
                  softWrap: true,
                  style: const TextStyle(
                    color: AppColors.headingDark,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
