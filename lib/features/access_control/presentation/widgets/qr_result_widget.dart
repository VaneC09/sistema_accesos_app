// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : qr_result_widget.dart
// Módulo    : features/access_control/presentation/extension_dialog.dart
// Autor     : Omega Company
// Fecha     : 2026-05-29
// Versión   : 2.1.0
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/access_datasource.dart';
import '../../../../core/catalog/edificios_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/business/flujo_acceso_estados.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/config/app_config.dart';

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

  // Determina el motivo de rechazo de forma clara y específica
  String _motivoLegible() {
    final motivo = resultado.motivoRechazo?.toLowerCase().trim() ?? '';

    // Mensaje genérico del backend — distinguir antes/después de vigencia
    if (motivo.contains('expirado o aun no es valido') ||
        motivo.contains('expirado o aún no es válido')) {
      return _motivoSegunVigenciaQr();
    }

    // QR no encontrado en el sistema
    if (motivo.contains('no encontrado') || motivo.contains('no existe')) {
      return 'El código QR no existe en el sistema o fue eliminado.';
    }

    // QR cancelado (por solicitante, autorizador o sistema)
    if (motivo.contains('cancelado')) {
      return 'Este QR fue cancelado y ya no es válido para el acceso.';
    }

    // QR rechazado — la solicitud fue rechazada por el autorizador
    if (motivo.contains('rechazado') || motivo.contains('no autorizado')) {
      return 'La solicitud de visita fue rechazada por el autorizador.';
    }

    // Antes de vigencia — evaluar ANTES que "expirado" (mensaje legacy mezclaba ambos)
    if (_esAntesDeVigencia(motivo)) {
      if (motivo.contains('inicia a las')) {
        return _capitalizarPrimeraLetra(resultado.motivoRechazo ?? '');
      }
      final desde = resultado.vigenciaInicio.isNotEmpty
          ? _formatFechaHora(resultado.vigenciaInicio)
          : null;
      if (desde != null) {
        return 'El acceso aún no está permitido.\nInicia a las $desde hrs.';
      }
      return 'El acceso aún no está permitido. Espere el inicio de la ventana de visita.';
    }

    // QR expirado — después de vigencia_final (tolerancia después)
    if (_esDespuesDeVigencia(motivo)) {
      if (motivo.contains('termino a las')) {
        return _capitalizarPrimeraLetra(resultado.motivoRechazo ?? '');
      }
      final hasta = resultado.vigenciaFin.isNotEmpty
          ? _formatFechaHora(resultado.vigenciaFin)
          : null;
      if (hasta != null) {
        return 'El tiempo de visita ha expirado.\nVigencia hasta: $hasta hrs.';
      }
      return 'El tiempo de visita ha expirado.';
    }

    // QR ya utilizado — la entrada o salida ya fue registrada
    if (motivo.contains('ya utilizado') ||
        motivo.contains('ya fue usado') ||
        motivo.contains('ya registrado')) {
      return 'Este QR ya fue utilizado y no puede volver a emplearse.';
    }

    // QR inactivo / desactivado manualmente
    if (motivo.contains('inactivo') || motivo.contains('desactivado')) {
      return 'El código QR se encuentra inactivo. Contacte al administrador.';
    }

    // Lista de exclusión
    if (motivo.contains('exclusion') || motivo.contains('exclusión')) {
      return resultado.motivoRechazo?.trim().isNotEmpty == true
          ? _capitalizarPrimeraLetra(resultado.motivoRechazo!)
          : 'El visitante se encuentra en la lista de exclusión y no puede ingresar.';
    }

    // Solicitud pendiente — aún no ha sido autorizada
    if (motivo.contains('pendiente') || motivo.contains('sin autorizar')) {
      return 'La solicitud de visita aún no ha sido autorizada.';
    }

    if (motivo.contains('ventana de la visita ya vencio') ||
        motivo.contains('ventana de la visita ya venció')) {
      return 'La ventana de la visita ya venció.\nEl acceso por este QR ya no está permitido.';
    }

    if (motivo.contains('consulta ya finalizo') ||
        motivo.contains('consulta ya finalizó')) {
      return 'La consulta ya finalizó.\nRegistre una nueva visita de consulta si aplica.';
    }

    if (motivo.contains('consulta no esta activa') ||
        motivo.contains('consulta no está activa')) {
      return 'La visita de consulta no está activa para registrar entrada.';
    }

    // Acceso fuera del horario permitido
    if (motivo.contains('horario') || motivo.contains('fuera de horario')) {
      return 'El acceso no está permitido fuera del horario autorizado.';
    }

    // Fallback — motivo desconocido o genérico
    return motivo.isNotEmpty ? motivo : 'Acceso no autorizado.';
  }

  bool _esAntesDeVigencia(String motivo) {
    return motivo.contains('aun no esta permitido') ||
        motivo.contains('acceso aun no') ||
        motivo.contains('aun no es valido') ||
        motivo.contains('aún no es válido') ||
        motivo.contains('no ha iniciado') ||
        motivo.contains('inicia a las');
  }

  bool _esDespuesDeVigencia(String motivo) {
    if (motivo.contains('tiempo de visita ha expirado') ||
        motivo.contains('termino a las')) {
      return true;
    }
    if (_esAntesDeVigencia(motivo)) return false;
    return motivo.contains('expirado') ||
        motivo.contains('venció') ||
        motivo.contains('pasó') ||
        motivo.contains('vencido');
  }

  String _capitalizarPrimeraLetra(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return texto;
    return t[0].toUpperCase() + t.substring(1);
  }

  String _motivoSegunVigenciaQr() {
    try {
      final ahora = DateTime.now();
      if (resultado.vigenciaInicio.isNotEmpty) {
        final inicio = DateTime.parse(resultado.vigenciaInicio).toLocal();
        if (ahora.isBefore(inicio)) {
          return 'El acceso aún no está permitido.\n'
              'Inicia a las ${_formatFechaHora(resultado.vigenciaInicio)} hrs.';
        }
      }
      if (resultado.vigenciaFin.isNotEmpty) {
        final fin = DateTime.parse(resultado.vigenciaFin).toLocal();
        if (ahora.isAfter(fin)) {
          return 'El tiempo de visita ha expirado.\n'
              'Vigencia hasta: ${_formatFechaHora(resultado.vigenciaFin)} hrs.';
        }
      }
    } catch (_) {}
    return 'El acceso no está permitido en este momento.';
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
            softWrap: true,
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
              softWrap: true,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colorPrin.withOpacity(0.85),
              ),
            ),
          ],

          // ── Autocompletado (solo visitas con solicitante, no evento/consulta) ─
          if (concedido &&
              !resultado.esEvento &&
              !resultado.esConsulta &&
              resultado.estadosAutocompletados.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              FlujoAccesoEstados.mensajeAutocompletado(
                resultado.estadosAutocompletados,
              ),
              textAlign: TextAlign.center,
              softWrap: true,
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
              contenido: EdificiosCatalog.etiquetaUi(resultado.lugarEncuentro),
            ),
          ],

          if (!resultado.esConsulta && resultado.nombreSolicitante.isNotEmpty) ...[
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
                      _motivoLegible(),
                      softWrap: true,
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

            // TODO: Boton de extension de tiempo — oculto hasta implementacion completa
            // if (resultado.idQr > 0 &&
            //     (resultado.motivoRechazo?.contains('expirado') == true ||
            //         resultado.motivoRechazo?.contains('pasó') == true)) ...[
            //   const SizedBox(height: AppSpacing.md),
            //   SizedBox(
            //     width: double.infinity,
            //     child: OutlinedButton.icon(
            //       onPressed: () => _solicitarExtension(context),
            //       icon: const Icon(
            //         Icons.timer_outlined,
            //         color: AppColors.primaryCoral,
            //       ),
            //       label: const Text(
            //         'Notificar al anfitrion para extender tiempo',
            //         style: TextStyle(color: AppColors.primaryCoral),
            //       ),
            //       style: OutlinedButton.styleFrom(
            //         side: const BorderSide(color: AppColors.primaryCoral),
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            //         ),
            //       ),
            //     ),
            //   ),
            // ],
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

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificacion enviada al anfitrion.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo enviar la notificacion. Intenta de nuevo.'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
                softWrap: true,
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
                softWrap: true,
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