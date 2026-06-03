// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_request_card_widget.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit request card without overflow (§7.1.4).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/catalog/buildings_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_semantic_colors.dart';
import '../../../../core/widgets/status_badge_widget.dart';
import '../../data/visit_request_model.dart';

class VisitRequestCardWidget extends StatelessWidget {
  final VisitRequestModel solicitud;
  final VoidCallback? onTap;

  const VisitRequestCardWidget({
    super.key,
    required this.solicitud,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.baseSurface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        splashColor: AppColors.subtleWarm,
        highlightColor: AppColors.subtleWarm,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: Border.all(color: AppColors.surface),
            boxShadow: [
              BoxShadow(
                color: AppColors.surface,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.spaceSm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppSemanticColors.visitStatusStripe(
                      solicitud.estado,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.spaceSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              solicitud.tipoVisita,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepNavy,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.spaceXs),
                          Flexible(
                            child: StatusBadgeWidget.visitStatus(
                              solicitud.estado,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.spaceXs),
                      Text(
                        BuildingsCatalog.etiquetaUi(solicitud.lugarDestino),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.neutralGrey,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spaceXs),
                      Text(
                        _formatearFecha(solicitud.fechaVisita),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.steelBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.spaceXs),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.neutralGrey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} '
        '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }
}
