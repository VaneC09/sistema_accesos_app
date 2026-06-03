// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : critical_button_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Critical action button — Action Red (MPF §7.6.2).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | Delete/reject button style
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../theme/app_semantic_colors.dart';

/// Full-width critical button (delete, reject).
class CriticalButtonWidget extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;
  final IconData? icono;

  const CriticalButtonWidget({
    super.key,
    required this.texto,
    this.onPressed,
    this.cargando = false,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.alturaBoton,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: cargando ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.actionRed,
          foregroundColor: AppSemanticColors.onPrimary,
          disabledBackgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
        child: cargando
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppSemanticColors.onPrimary,
                ),
              )
            : icono != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icono, size: AppSpacing.iconoSmall),
                      const SizedBox(width: AppSpacing.spaceSm),
                      Text(texto),
                    ],
                  )
                : Text(texto),
      ),
    );
  }
}
