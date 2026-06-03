// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitante_form_widget.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Single visitor form widget (RF-013).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/validators/correo_visitante_validator.dart';
import '../../../../core/widgets/app_section_title_widget.dart';

class VisitanteFormWidget extends StatelessWidget {
  final int indice;
  final TextEditingController nombreController;
  final TextEditingController apellidosController;
  final TextEditingController correoController;
  final VoidCallback? onEliminar;
  final bool mostrarEliminar;

  const VisitanteFormWidget({
    super.key,
    required this.indice,
    required this.nombreController,
    required this.apellidosController,
    required this.correoController,
    this.onEliminar,
    this.mostrarEliminar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: AppColors.surface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppSectionTitleWidget(
                  titulo: 'Visitante ${indice + 1}',
                ),
              ),
              if (mostrarEliminar)
                IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline_rounded,
                    color: AppColors.actionRed,
                  ),
                  onPressed: onEliminar,
                  tooltip: 'Quitar visitante',
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTactil,
                    minHeight: AppSpacing.minTactil,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.spaceXs),
          TextFormField(
            controller: nombreController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nombre(s)',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Ingrese el nombre (mínimo 2 caracteres)';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.separacionCampos),
          TextFormField(
            controller: apellidosController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Apellidos',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Ingrese los apellidos (mínimo 2 caracteres)';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.separacionCampos),
          TextFormField(
            controller: correoController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppStrings.errorCorreoInvalido;
              }
              return CorreoVisitanteValidator.validarFormulario(value);
            },
          ),
        ],
      ),
    );
  }
}