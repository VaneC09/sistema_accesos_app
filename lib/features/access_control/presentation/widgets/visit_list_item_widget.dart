// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_list_item_widget.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Today visit list item widget (RF-025).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/business/flujo_acceso_estados.dart';
import '../../../../core/catalog/edificios_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../data/access_model.dart';

class VisitListItemWidget extends StatelessWidget {
  final VisitaHoyModel visita;
  final VoidCallback? onTap;

  const VisitListItemWidget({
    super.key,
    required this.visita,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.baseSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(color: AppColors.surface),
        ),
        child: Row(
          children: [
            // Indicadores de entrada/salida
            Column(
              children: [
                Icon(
                  Icons.login_rounded,
                  size: 20,
                  color: visita.entradaRegistrada
                      ? AppColors.successGreen
                      : AppColors.surface,
                ),
                const SizedBox(height: AppSpacing.xs),
                Icon(
                  Icons.logout_rounded,
                  size: 20,
                  color: visita.salidaRegistrada
                      ? AppColors.successGreen
                      : AppColors.surface,
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),

            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visita.nombreVisitante,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepNavy,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (visita.motivoVisita.isNotEmpty)
                    Text(
                      visita.motivoVisita,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.steelBlue,
                      ),
                    ),
                  if (visita.lugarEncuentro.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      EdificiosCatalog.etiquetaUi(visita.lugarEncuentro),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.headingDark,
                      ),
                    ),
                  ],
                  if (visita.departamentoSolicitante.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      visita.departamentoSolicitante,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.neutralGrey,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _formatearHora(visita.horaVisita),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.neutralGrey,
                    ),
                  ),
                ],
              ),
            ),

            // Estado
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: _colorEstado(visita.idEstadoSolicitud)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                visita.estadoEtiqueta,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: _colorEstado(visita.idEstadoSolicitud),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorEstado(int idEstado) {
    switch (idEstado) {
      case FlujoAccesoEstados.autorizada:
        return AppColors.successGreen;
      case FlujoAccesoEstados.enInstitucion:
        return AppColors.steelBlue;
      case FlujoAccesoEstados.enEncuentro:
        return AppColors.primaryCoral;
      case FlujoAccesoEstados.enTransitoSalida:
        return AppColors.headingDark;
      case FlujoAccesoEstados.finalizada:
        return AppColors.neutralGrey;
      default:
        return AppColors.headingDark;
    }
  }

  String _formatearHora(DateTime hora) {
    return '${hora.hour}:${hora.minute.toString().padLeft(2, '0')}';
  }
}