// =============================================================================
// Diálogo: visitante en lista de exclusión — no puede crear solicitud / consulta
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
          Icon(
            Icons.block_rounded,
            color: AppColors.actionRed,
            size: 28,
          ),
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
          child: const Text(
            AppStrings.botonAceptar,
            style: TextStyle(color: AppColors.headingDark),
          ),
        ),
      ],
    ),
  );
}

bool mensajeIndicaExclusion(String mensaje) {
  final m = mensaje.toLowerCase();
  return m.contains('exclusion') ||
      m.contains('exclusión') ||
      m.contains('no se le permite');
}
