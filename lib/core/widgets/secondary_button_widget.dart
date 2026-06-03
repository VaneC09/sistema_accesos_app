// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : secondary_button_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Full-width secondary outline button (MPF §7.5.1).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Secondary outline button — full width on mobile.
class SecondaryButtonWidget extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;

  const SecondaryButtonWidget({
    super.key,
    required this.texto,
    this.onPressed,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.alturaBoton,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: cargando ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.headingDark,
          side: const BorderSide(color: AppColors.headingDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
        child: cargando
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(texto),
      ),
    );
  }
}
