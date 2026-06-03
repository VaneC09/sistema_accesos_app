// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : authorization_card_widget.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Pending authorization card widget.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/status_badge_widget.dart';
import '../../data/authorization_model.dart';

class AuthorizationCardWidget extends StatelessWidget {
  final AuthorizationModel solicitud;
  final VoidCallback? onTap;

  const AuthorizationCardWidget({
    super.key,
    required this.solicitud,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spaceSm),
      child: Material(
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
            border: Border.all(color: AppColors.headingSky),
          ),
          child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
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
                  child: StatusBadgeWidget.visitStatus('Pendiente'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 16,
                  color: AppColors.neutralGrey,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solicitante: ${solicitud.nombreAnfitrion}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepNavy,
                        ),
                      ),
                      if (solicitud.usuarioSolicitante.isNotEmpty &&
                          solicitud.usuarioSolicitante !=
                              solicitud.nombreAnfitrion)
                        Text(
                          '@${solicitud.usuarioSolicitante}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.steelBlue,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            _TextoConIcono(
              icono: Icons.location_on_outlined,
              texto: solicitud.lugarDestino,
            ),
            if (solicitud.motivoVisita.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              _TextoConIcono(
                icono: Icons.notes_rounded,
                texto: solicitud.motivoVisita,
              ),
            ],
            const SizedBox(height: AppSpacing.xs),

            // Fecha
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.neutralGrey,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  _formatearFecha(solicitud.fechaVisita),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.steelBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // Visitantes
            Row(
              children: [
                const Icon(
                  Icons.group_outlined,
                  size: 16,
                  color: AppColors.neutralGrey,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${solicitud.visitantes.length} visitante(s)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.steelBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
          ),
        ),
      ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }
}

class _TextoConIcono extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _TextoConIcono({
    required this.icono,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 16, color: AppColors.neutralGrey),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.steelBlue,
            ),
            softWrap: true,
          ),
        ),
      ],
    );
  }
}