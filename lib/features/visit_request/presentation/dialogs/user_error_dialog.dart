// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : user_error_dialog.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Standard user-facing error dialog (MPF §4.4).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/errors/error_message_presenter.dart';

void showUserErrorDialog(
  BuildContext context, {
  required String mensaje,
  AppException? excepcion,
}) {
  final ui = excepcion != null
      ? ErrorMessagePresenter.desdeExcepcion(excepcion)
      : ErrorMessagePresenter.desdeTexto(mensaje);

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.baseSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
      ),
      title: Text(
        ui.titulo,
        softWrap: true,
        style: const TextStyle(
          color: AppColors.deepNavy,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        ui.detalle,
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
          style: TextButton.styleFrom(
            minimumSize: const Size(
              AppSpacing.minTactil,
              AppSpacing.minTactil,
            ),
          ),
          child: const Text(AppStrings.botonAceptar),
        ),
      ],
    ),
  );
}

bool messageIndicatesExclusion(String mensaje) {
  final lower = mensaje.toLowerCase();
  return lower.contains('exclusion_lista') ||
      lower.contains('exclusion') ||
      lower.contains('exclusión') ||
      lower.contains('no se le permite');
}
