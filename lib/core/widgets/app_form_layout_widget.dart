// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_form_layout_widget.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Standard scrollable form layout (MPF-OMEGA-05 §7.1.5).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Standard container: scroll, padding, and [Form] — MPF §7.1.5.
class AppFormLayoutWidget extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final AutovalidateMode autovalidateMode;
  final bool mostrarTarjeta;

  const AppFormLayoutWidget({
    super.key,
    required this.formKey,
    required this.children,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.mostrarTarjeta = true,
  });

  @override
  Widget build(BuildContext context) {
    final contenido = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
      child: Form(
        key: formKey,
        autovalidateMode: autovalidateMode,
        child: mostrarTarjeta
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.spaceSm),
                decoration: BoxDecoration(
                  color: AppColors.baseSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                  border: Border.all(color: AppColors.surface),
                ),
                child: contenido,
              )
            : contenido,
      ),
    );
  }
}
