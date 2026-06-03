// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_result_widget.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR scan result display widget.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../../data/access_datasource.dart';
import '../../../../core/catalog/buildings_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/business/access_flow_states.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../business/qr_scan_mensajes.dart';
import '../../data/access_model.dart';

class QrResultWidget extends StatelessWidget {
  final QrScanResultModel resultado;
  final VoidCallback? onExtenderTiempo;
  final VoidCallback? onNuevoEscaneo;

  const QrResultWidget({
    super.key,
    required this.resultado,
    this.onExtenderTiempo,
    this.onNuevoEscaneo,
  });

  // ── Helpers de formato ────────────────────────────────────────────────────

  String _formatHora(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final h  = dt.hour.toString().padLeft(2, '0');
      final m  = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return '--:--';
    }
  }

  String _formatFechaHora(String iso) {
    try {
      final dt  = DateTime.parse(iso).toLocal();
      final dia = dt.day.toString().padLeft(2, '0');
      final mes = dt.month.toString().padLeft(2, '0');
      final h   = dt.hour.toString().padLeft(2, '0');
      final m   = dt.minute.toString().padLeft(2, '0');
      return '$dia/$mes/${dt.year}  $h:$m';
    } catch (_) {
      return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool concedido  = resultado.accesoConcedido;
    final Color colorPrin = concedido ? AppColors.successGreen : AppColors.actionRed;
    final String? subtituloExito =
        concedido ? QrScanMensajes.subtituloExito(resultado) : null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorPrin.withOpacity(0.07),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: colorPrin, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          // ── Icono + Estado ───────────────────────────────────────────────
          Icon(
            concedido ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 64,
            color: colorPrin,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            concedido
                ? QrScanMensajes.tituloExito(resultado)
                : AppStrings.accesoDenegado,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colorPrin,
            ),
          ),
          if (subtituloExito != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtituloExito,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colorPrin.withOpacity(0.85),
              ),
            ),
          ],

          // ── Autocompletado de flujo (solo visitas, no eventos) ───────────
          if (concedido &&
              !resultado.esEvento &&
              resultado.estadosAutocompletados.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AccessFlowStates.mensajeAutocompletado(
                resultado.estadosAutocompletados,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.steelBlue,
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),

          if (resultado.esEvento) ...[
            _seccion(
              icono: Icons.groups_rounded,
              titulo: 'Evento grupal',
              contenido: resultado.eventoTipo?.isNotEmpty == true
                  ? resultado.eventoTipo!
                  : 'Evento',
            ),
            if (resultado.eventoResponsable?.isNotEmpty == true) ...[
              const SizedBox(height: AppSpacing.sm),
              _seccion(
                icono: Icons.badge_rounded,
                titulo: 'Responsable',
                contenido: resultado.eventoResponsable!,
              ),
            ],
            if (resultado.eventoNumeroPersonas != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _seccion(
                icono: Icons.people_rounded,
                titulo: 'Personas',
                contenido: '${resultado.eventoNumeroPersonas}',
              ),
            ],
            if (resultado.eventoFecha?.isNotEmpty == true) ...[
              const SizedBox(height: AppSpacing.sm),
              _seccion(
                icono: Icons.event_rounded,
                titulo: 'Fecha del evento',
                contenido: _formatFechaHora(resultado.eventoFecha!),
              ),
            ],
          ] else ...[
            _seccion(
              icono: Icons.person_rounded,
              titulo: resultado.esConsulta ? 'Visitante (consulta)' : 'Visitante',
              contenido: resultado.nombreVisitante.isNotEmpty
                  ? resultado.nombreVisitante
                  : '—',
            ),
            if (resultado.motivoVisita.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _seccion(
                icono: Icons.description_rounded,
                titulo: 'Motivo de visita',
                contenido: resultado.motivoVisita,
              ),
            ],
          ],

          if (resultado.lugarEncuentro.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _seccion(
              icono: Icons.location_on_rounded,
              titulo: 'Lugar de encuentro',
              contenido: BuildingsCatalog.etiquetaUi(resultado.lugarEncuentro),
            ),
          ],

          if (resultado.nombreSolicitante.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _seccion(
              icono: Icons.badge_rounded,
              titulo: 'Solicitante / Anfitrion',
              contenido: resultado.departamentoSolicitante.isNotEmpty
                  ? '${resultado.nombreSolicitante}\n${resultado.departamentoSolicitante}'
                  : resultado.nombreSolicitante,
            ),
          ],

          // ── Vigencia y tolerancia ────────────────────────────────────────
          if (resultado.vigenciaInicio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _seccion(
              icono: Icons.schedule_rounded,
              titulo: 'Ventana de acceso',
              contenido: _buildVentanaAcceso(),
            ),
          ],

          // ── Motivo de rechazo ────────────────────────────────────────────
          if (!concedido) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.actionRed.withOpacity(0.08),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                border: Border.all(color: AppColors.actionRed.withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.actionRed,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      QrScanMensajes.motivoRechazo(resultado),
                      style: const TextStyle(
                        color: AppColors.actionRed,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (resultado.idQr > 0 && resultado.llegaTarde) ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onExtenderTiempo ?? () => _solicitarExtension(context),
                  icon: const Icon(
                    Icons.timer_outlined,
                    color: AppColors.primaryCoral,
                  ),
                  label: const Text(
                    AppStrings.botonNotificarExtensionAnfitrion,
                    style: TextStyle(color: AppColors.primaryCoral),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryCoral),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusMedium),
                    ),
                  ),
                ),
              ),
            ],
          ],

          const SizedBox(height: AppSpacing.xl),

          // ── Boton nuevo escaneo ──────────────────────────────────────────
          if (onNuevoEscaneo != null)
            TextButton.icon(
              onPressed: onNuevoEscaneo,
              icon: const Icon(
                Icons.qr_code_scanner_rounded,
                color: AppColors.neutralGrey,
              ),
              label: const Text(
                'Nuevo escaneo',
                style: TextStyle(color: AppColors.neutralGrey),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _solicitarExtension(BuildContext context) async {
    try {
      final datasource = AccessDatasource();
      await datasource.solicitarExtension(idQr: resultado.idQr);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.exitoNotificacionExtension),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensaje),
          backgroundColor: AppColors.actionRed,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.errorNotificacionExtension),
          backgroundColor: AppColors.actionRed,
        ),
      );
    }
  }

  // ── Ventana de acceso con tolerancia ─────────────────────────────────────
  String _buildVentanaAcceso() {
    try {
      final inicio = DateTime.parse(resultado.vigenciaInicio).toLocal();
      final fin    = DateTime.parse(resultado.vigenciaFin).toLocal();

      final horaInicio = _formatHora(resultado.vigenciaInicio);
      final horaFin    = _formatHora(resultado.vigenciaFin);

      String detalle = '$horaInicio — $horaFin';

      if (resultado.toleranciaAntes > 0 || resultado.toleranciaDespues > 0) {
        detalle += '\n(Tolerancia: ';
        if (resultado.toleranciaAntes > 0) {
          detalle += '${resultado.toleranciaAntes} min antes';
        }
        if (resultado.toleranciaAntes > 0 && resultado.toleranciaDespues > 0) {
          detalle += ', ';
        }
        if (resultado.toleranciaDespues > 0) {
          detalle += '${resultado.toleranciaDespues} min despues';
        }
        detalle += ')';
      }

      return detalle;
    } catch (_) {
      return '—';
    }
  }

  // ── Widget de seccion de informacion ─────────────────────────────────────
  Widget _seccion({
    required IconData icono,
    required String titulo,
    required String contenido,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 18, color: AppColors.steelBlue),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.neutralGrey,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                contenido,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.deepNavy,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}