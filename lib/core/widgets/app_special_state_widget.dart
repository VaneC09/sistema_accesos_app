// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_special_state_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Empty, error, or offline special-state view (§7.1.11).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../theme/app_typography.dart';
import 'primary_button_widget.dart';

/// Special state view: empty, error, or offline.
class AppSpecialStateWidget extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final String? textoAccion;
  final VoidCallback? onAccion;
  final Color colorIcono;

  const AppSpecialStateWidget({
    super.key,
    required this.icono,
    required this.titulo,
    required this.descripcion,
    this.textoAccion,
    this.onAccion,
    this.colorIcono = AppColors.neutralGrey,
  });

  const AppSpecialStateWidget.vacio({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.textoAccion,
    this.onAccion,
  })  : icono = Icons.inbox_outlined,
        colorIcono = AppColors.neutralGrey;

  const AppSpecialStateWidget.error({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.textoAccion,
    this.onAccion,
  })  : icono = Icons.error_outline_rounded,
        colorIcono = AppColors.actionRed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: AppSpacing.iconoLarge, color: colorIcono),
            const SizedBox(height: AppSpacing.spaceMd),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: AppTypography.encabezadoSeccion(context),
            ),
            const SizedBox(height: AppSpacing.spaceXs),
            Text(
              descripcion,
              textAlign: TextAlign.center,
              style: AppTypography.cuerpo(context),
            ),
            if (textoAccion != null && onAccion != null) ...[
              const SizedBox(height: AppSpacing.spaceLg),
              PrimaryButtonWidget(
                texto: textoAccion!,
                onPressed: onAccion,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
