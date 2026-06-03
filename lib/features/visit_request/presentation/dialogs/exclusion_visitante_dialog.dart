// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : exclusion_visitante_dialog.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor exclusion list dialog.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';

void mostrarDialogoExclusionVisitante(
  BuildContext context, {
  required List<String> nombresVisitantes,
  String? mensaje,
}) {
  final texto = mensaje?.trim().isNotEmpty == true
      ? mensaje!.trim()
      : AppStrings.mensajeNoPermitidoExclusion(nombresVisitantes);

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.baseSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
      ),
      title: const Row(
        children: [
          Icon(Icons.block_rounded, color: AppColors.actionRed, size: 28),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppStrings.tituloAvisoExclusion,
              softWrap: true,
              style: TextStyle(
                color: AppColors.deepNavy,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        texto,
        softWrap: true,
        style: const TextStyle(
          color: AppColors.onyxGrey,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text(AppStrings.botonAceptar),
        ),
      ],
    ),
  );
}
