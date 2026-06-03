// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : visit_detail_screen.dart
// Módulo    : features/visit_request/presentation/screens
// Autor     : Omega Company
// Fecha     : 2026-05-27
// Versión   : 1.0.1
// Descripción: Pantalla de detalle de solicitud de visita — RF-017
// Cambio    : Agrega botón para enviar QR al visitante cuando la solicitud
//             está autorizada.
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/catalog/edificios_catalog.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../qr_generation/business/qr_generation_validator.dart';
import '../../../qr_generation/data/qr_generation_model.dart';
import '../../../qr_generation/data/qr_generation_repository.dart';
import '../../business/cancelacion_visita_rules.dart';
import '../../business/qr_envio_tracker.dart';
import '../../business/qr_envio_visita_rules.dart';
import '../../data/visit_request_model.dart';
import '../../data/visit_request_repository.dart';
import '../dialogs/cancel_visit_dialog.dart';

class VisitDetailScreen extends StatefulWidget {
  final int idSolicitud;

  const VisitDetailScreen({
    super.key,
    required this.idSolicitud,
  });

  @override
  State<VisitDetailScreen> createState() => _VisitDetailScreenState();
}

class _DetalleSolicitudData {
  final VisitRequestModel solicitud;
  final QrGenerationModel? qr;
  final int contadorEnvios;

  const _DetalleSolicitudData({
    required this.solicitud,
    this.qr,
    required this.contadorEnvios,
  });

  /// Total de envíos permitidos (1 inicial + reenvíos).
  int get maxEnviosQr =>
      (qr?.maxReenvios ?? AppConfig.maxReenviosQr) + 1;

  bool get puedeMostrarEnvioQr => QrEnvioVisitaRules.puedeMostrarEnvioQr(
        idEstadoSolicitud: solicitud.idEstadoSolicitud,
        estado: solicitud.estado,
        fechaVisita: solicitud.fechaVisita,
      );

  bool get puedeEnviarEmail =>
      puedeMostrarEnvioQr && QrEnvioTracker.puedeEnviar(contadorEnvios);

  bool get mostrarAccionGestion =>
      CancelacionVisitaRules.mostrarAccionGestion(solicitud: solicitud);

  bool get esEliminar =>
      CancelacionVisitaRules.esEliminar(solicitud: solicitud);

  bool get esCancelar =>
      CancelacionVisitaRules.esCancelar(solicitud: solicitud);

  bool get accionHabilitada => esEliminar
      ? CancelacionVisitaRules.puedeEliminar(solicitud: solicitud)
      : CancelacionVisitaRules.puedeCancelar(solicitud: solicitud);

  String? get avisoVisitaNoRealizada =>
      CancelacionVisitaRules.mensajeVisitaNoRealizada(solicitud: solicitud);

  String? get avisoGestion =>
      CancelacionVisitaRules.mensajeNoDisponible(solicitud: solicitud);
}

class _VisitDetailScreenState extends State<VisitDetailScreen> {
  final VisitRequestRepository _repository = VisitRequestRepository();
  final QrGenerationRepository _qrRepository = QrGenerationRepository();

  late Future<_DetalleSolicitudData> _futureDetalle;

  bool _enviandoQr = false;
  bool _gestionandoSolicitud = false;

  @override
  void initState() {
    super.initState();
    _futureDetalle = _cargarDetalle();
  }

  Future<_DetalleSolicitudData> _cargarDetalle() async {
    final solicitud = await _repository.obtenerDetalle(widget.idSolicitud);
    QrGenerationModel? qr;

    if (QrEnvioVisitaRules.puedeMostrarEnvioQr(
      idEstadoSolicitud: solicitud.idEstadoSolicitud,
      estado: solicitud.estado,
      fechaVisita: solicitud.fechaVisita,
    )) {
      try {
        final lista = await _qrRepository.obtenerQrSolicitud(widget.idSolicitud);
        if (lista.isNotEmpty) qr = lista.first;
      } catch (_) {}
    }

    final reenviosApi = qr?.reenvios ?? solicitud.reenviosQr;
    await QrEnvioTracker.sincronizarDesdeApi(widget.idSolicitud, reenviosApi);
    final contador = await QrEnvioTracker.contadorEfectivo(
      idSolicitud: widget.idSolicitud,
      reenviosApi: reenviosApi,
    );

    return _DetalleSolicitudData(
      solicitud: solicitud,
      qr: qr,
      contadorEnvios: contador,
    );
  }

  Future<void> _recargar() async {
    setState(() {
      _futureDetalle = _cargarDetalle();
    });
  }

  Future<void> _gestionarSolicitud(_DetalleSolicitudData detalle) async {
    final idSolicitud = detalle.solicitud.idSolicitud;
    if (idSolicitud == null) return;

    final esEliminar = detalle.esEliminar;

    final confirmar = esEliminar
        ? await _confirmarEliminar(enviaCorreo: detalle.solicitud.visitaNoRealizada == true)
        : await CancelVisitDialog.mostrar(context);
    if (confirmar != true || !mounted) return;

    setState(() => _gestionandoSolicitud = true);

    try {
      if (esEliminar) {
        final mensaje = await _repository.eliminarSolicitud(idSolicitud);
        if (!mounted) return;
        final correoOk = mensaje.contains('correo de cancelación') ||
            mensaje.contains('notificó por correo');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            backgroundColor: correoOk
                ? AppColors.successGreen
                : AppColors.successGreen,
            duration: const Duration(seconds: 5),
          ),
        );
      } else {
        final resultado = await _repository.cancelarSolicitud(idSolicitud);
        if (!mounted) return;
        final mensaje = resultado.mensajeParaUsuario;
        final color = resultado.esExitoConCorreo
            ? AppColors.successGreen
            : (resultado.servidorSinConfirmacionCorreo ||
                    (resultado.visitantesTotal > 0 &&
                        !resultado.correoCancelacionEnviado))
                ? AppColors.warningOrange
                : AppColors.successGreen;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            backgroundColor: color,
            duration: const Duration(seconds: 6),
          ),
        );
      }
      Navigator.pop(context, true);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensaje),
          backgroundColor: AppColors.actionRed,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            esEliminar
                ? 'No fue posible eliminar la solicitud'
                : 'No fue posible cancelar la solicitud',
          ),
          backgroundColor: AppColors.actionRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _gestionandoSolicitud = false);
    }
  }

  Future<bool?> _confirmarEliminar({bool enviaCorreo = false}) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar solicitud'),
        content: Text(
          enviaCorreo
              ? 'Se cancelará la visita, se notificará por correo a los visitantes y se eliminará del listado.'
              : '¿Eliminar esta solicitud del listado? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppColors.actionRed),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _enviarQrAlVisitante(_DetalleSolicitudData detalle) async {
    final idSolicitud = detalle.solicitud.idSolicitud;

    if (idSolicitud == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo identificar la solicitud.'),
          backgroundColor: AppColors.actionRed,
        ),
      );
      return;
    }

    if (!detalle.puedeEnviarEmail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.limiteReenvios),
          backgroundColor: AppColors.actionRed,
        ),
      );
      return;
    }

    final esPrimerEnvio = detalle.contadorEnvios == 0;

    try {
      QrGenerationValidator.validarEnvioQrSolicitud(
        idEstadoSolicitud: detalle.solicitud.idEstadoSolicitud,
        estadoNombre: detalle.solicitud.estado,
        fechaVisita: detalle.solicitud.fechaVisita,
      );
      if (!esPrimerEnvio && detalle.qr != null) {
        QrGenerationValidator.validarReenvio(detalle.qr!);
      }
    } on ValidationException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensaje),
          backgroundColor: AppColors.actionRed,
        ),
      );
      return;
    }

    setState(() => _enviandoQr = true);

    try {
      final String mensaje;

      if (esPrimerEnvio) {
        mensaje = await _repository.enviarQr(idSolicitud);
      } else {
        mensaje = await _repository.reenviarQr(idSolicitud);
      }

      await QrEnvioTracker.registrarEnvio(idSolicitud);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: AppColors.successGreen,
        ),
      );
      await _recargar();
    } on ValidationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensaje),
          backgroundColor: AppColors.actionRed,
        ),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensaje),
          backgroundColor: AppColors.actionRed,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.errorEnvioQr),
          backgroundColor: AppColors.actionRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _enviandoQr = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DetalleSolicitudData>(
      future: _futureDetalle,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.baseSurface,
            appBar: AppBar(
              backgroundColor: AppColors.primaryCoral,
              title: const Text(
                'Detalle de solicitud',
                style: TextStyle(color: AppColors.baseSurface),
              ),
            ),
            body: const LoadingWidget(mensaje: 'Cargando detalle...'),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.baseSurface,
            appBar: AppBar(backgroundColor: AppColors.primaryCoral),
            body: ErrorMessageWidget(
              mensaje: 'No fue posible cargar el detalle de la solicitud.',
              onReintentar: _recargar,
            ),
          );
        }

        final detalle = snapshot.data;

        if (detalle == null) {
          return Scaffold(
            backgroundColor: AppColors.baseSurface,
            appBar: AppBar(backgroundColor: AppColors.primaryCoral),
            body: ErrorMessageWidget(
              mensaje: 'No se encontró la solicitud.',
              onReintentar: _recargar,
            ),
          );
        }

          final solicitud = detalle.solicitud;
          final mostrarEnvioQr = detalle.puedeMostrarEnvioQr;
          final mostrarBarraAcciones = mostrarEnvioQr ||
              (detalle.mostrarAccionGestion &&
                  (detalle.esCancelar || detalle.esEliminar));

          return Scaffold(
            backgroundColor: AppColors.baseSurface,
            appBar: AppBar(
              backgroundColor: AppColors.primaryCoral,
              title: const Text(
                'Detalle de solicitud',
                style: TextStyle(color: AppColors.baseSurface),
              ),
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.baseSurface,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: RefreshIndicator(
            onRefresh: _recargar,
            color: AppColors.primaryCoral,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                        _EncabezadoSolicitud(solicitud: solicitud),
                        const SizedBox(height: AppSpacing.md),
                        _SeccionDetalle(
                          titulo: 'Información de la visita',
                          icono: Icons.assignment_outlined,
                          children: [
                            _FilaDetalle(
                              icono: Icons.confirmation_number_outlined,
                              titulo: 'Folio',
                              valor: solicitud.folio ?? 'Sin folio',
                            ),
                            _FilaDetalle(
                              icono: Icons.category_outlined,
                              titulo: 'Tipo de visita',
                              valor: solicitud.tipoVisita,
                            ),
                            _FilaDetalle(
                              icono: Icons.location_on_outlined,
                              titulo: 'Lugar de encuentro',
                              valor: EdificiosCatalog.etiquetaUi(
                                solicitud.lugarDestino,
                              ),
                            ),
                            _FilaDetalle(
                              icono: Icons.calendar_today_outlined,
                              titulo: 'Fecha y hora',
                              valor: _formatearFecha(solicitud.fechaVisita),
                            ),
                            _FilaDetalle(
                              icono: Icons.access_time_outlined,
                              titulo: 'Tolerancia',
                              valor:
                                  '${solicitud.toleranciaAntesMinutos} min antes / ${solicitud.toleranciaDespuesMinutos} min después',
                            ),
                            _FilaDetalle(
                              icono: Icons.notes_outlined,
                              titulo: 'Motivo',
                              valor: solicitud.motivoVisita,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SeccionDetalle(
                          titulo: solicitud.esGrupal
                              ? 'Visitantes del grupo'
                              : 'Visitante',
                          icono: Icons.people_alt_outlined,
                          children: solicitud.visitantes.isEmpty
                              ? [
                                  const _FilaDetalle(
                                    icono: Icons.person_off_outlined,
                                    titulo: 'Visitantes',
                                    valor: 'No hay visitantes registrados',
                                  ),
                                ]
                              : solicitud.visitantes
                                  .asMap()
                                  .entries
                                  .map(
                                    (entry) => _VisitanteItem(
                                      indice: entry.key + 1,
                                      visitante: entry.value,
                                    ),
                                  )
                                  .toList(),
                        ),
                        if (mostrarEnvioQr) ...[
                          const SizedBox(height: AppSpacing.md),
                          _AvisoQrAutorizado(),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '${AppStrings.enviosQrContador}: ${detalle.contadorEnvios}/${detalle.maxEnviosQr}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.neutralGrey,
                            ),
                          ),
                          if (detalle.qr != null && !detalle.qr!.estaVigente)
                            const Padding(
                              padding: EdgeInsets.only(top: AppSpacing.xs),
                              child: Text(
                                'El QR no está vigente en este momento',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.warningOrange,
                                ),
                              ),
                            ),
                          if (!QrEnvioTracker.puedeEnviar(detalle.contadorEnvios))
                            const Padding(
                              padding: EdgeInsets.only(top: AppSpacing.sm),
                              child: Text(
                                AppStrings.limiteReenvios,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.actionRed,
                                ),
                              ),
                            ),
                        ],
                        if (detalle.avisoVisitaNoRealizada != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          _AvisoInformativo(
                            icono: Icons.event_busy_outlined,
                            color: AppColors.warningOrange,
                            mensaje: detalle.avisoVisitaNoRealizada!,
                          ),
                        ],
                        if (detalle.mostrarAccionGestion &&
                            !detalle.accionHabilitada &&
                            detalle.avisoGestion != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          _AvisoInformativo(
                            icono: Icons.info_outline_rounded,
                            color: AppColors.steelBlue,
                            mensaje: detalle.avisoGestion!,
                          ),
                        ],
                        if (solicitud.estado.toLowerCase() == 'pendiente') ...[
                          const SizedBox(height: AppSpacing.md),
                          _AvisoPendiente(),
                        ],
                        if (solicitud.estado.toLowerCase() == 'rechazada') ...[
                          const SizedBox(height: AppSpacing.md),
                          _AvisoRechazada(),
                        ],
                        if (solicitud.estado.toLowerCase() == 'cancelada') ...[
                          const SizedBox(height: AppSpacing.md),
                          _AvisoCancelada(),
                        ],
                        if (mostrarBarraAcciones) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _BarraAccionesDetalle(
                            detalle: detalle,
                            enviandoQr: _enviandoQr,
                            gestionando: _gestionandoSolicitud,
                            onEnviarQr: () => _enviarQrAlVisitante(detalle),
                            onGestionar: () => _gestionarSolicitud(detalle),
                          ),
                        ],
                        SizedBox(
                          height: MediaQuery.paddingOf(context).bottom +
                              AppSpacing.md,
                        ),
                ],
              ),
            ),
            ),
          );
        },
      );
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year.toString();

    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio $hora:$minuto';
  }
}

class _EncabezadoSolicitud extends StatelessWidget {
  final VisitRequestModel solicitud;

  const _EncabezadoSolicitud({
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    final colorEstado = _colorEstado(solicitud.estado);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(
          color: colorEstado.withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: colorEstado.withOpacity(0.15),
                child: Icon(
                  _iconoEstado(solicitud.estado),
                  color: colorEstado,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      solicitud.folio ?? 'Solicitud de visita',
                      style: const TextStyle(
                        color: AppColors.deepNavy,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      solicitud.esGrupal ? 'Visita grupal' : 'Visita individual',
                      style: const TextStyle(
                        color: AppColors.neutralGrey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colorEstado.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              solicitud.estado,
              style: TextStyle(
                color: colorEstado,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'autorizada':
        return AppColors.successGreen;
      case 'pendiente':
        return AppColors.warningOrange;
      case 'rechazada':
      case 'cancelada':
        return AppColors.actionRed;
      default:
        return AppColors.headingSky;
    }
  }

  IconData _iconoEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'autorizada':
        return Icons.check_circle_outline_rounded;
      case 'pendiente':
        return Icons.pending_actions_rounded;
      case 'rechazada':
        return Icons.cancel_outlined;
      case 'cancelada':
        return Icons.block_outlined;
      default:
        return Icons.info_outline_rounded;
    }
  }
}

class _SeccionDetalle extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final List<Widget> children;

  const _SeccionDetalle({
    required this.titulo,
    required this.icono,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.baseSurface,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icono,
                color: AppColors.primaryCoral,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                titulo,
                style: const TextStyle(
                  color: AppColors.deepNavy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

class _FilaDetalle extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const _FilaDetalle({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            size: 20,
            color: AppColors.steelBlue,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.neutralGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor.trim().isEmpty ? 'Sin información' : valor,
                  style: const TextStyle(
                    color: AppColors.headingDark,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitanteItem extends StatelessWidget {
  final int indice;
  final VisitanteModel visitante;

  const _VisitanteItem({
    required this.indice,
    required this.visitante,
  });

  @override
  Widget build(BuildContext context) {
    final nombreCompleto =
    '${visitante.nombre} ${visitante.apellidos}'.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryCoral.withOpacity(0.15),
            child: Text(
              indice.toString(),
              style: const TextStyle(
                color: AppColors.primaryCoral,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombreCompleto.isEmpty ? 'Visitante $indice' : nombreCompleto,
                  style: const TextStyle(
                    color: AppColors.deepNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  visitante.correo,
                  style: const TextStyle(
                    color: AppColors.neutralGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Acciones al final del detalle: envío de QR y cancelación/eliminación.
class _BarraAccionesDetalle extends StatelessWidget {
  final _DetalleSolicitudData detalle;
  final bool enviandoQr;
  final bool gestionando;
  final VoidCallback onEnviarQr;
  final VoidCallback onGestionar;

  const _BarraAccionesDetalle({
    required this.detalle,
    required this.enviandoQr,
    required this.gestionando,
    required this.onEnviarQr,
    required this.onGestionar,
  });

  @override
  Widget build(BuildContext context) {
    final mostrarQr = detalle.puedeMostrarEnvioQr;
    final mostrarGestion = detalle.mostrarAccionGestion &&
        (detalle.esCancelar || detalle.esEliminar);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mostrarQr) ...[
          _BotonEnviarQr(
            enviando: enviandoQr,
            habilitado: detalle.puedeEnviarEmail,
            textoBoton: detalle.contadorEnvios == 0
                ? 'Enviar QR al visitante'
                : 'Reenviar QR al visitante',
            onPressed: detalle.puedeEnviarEmail ? onEnviarQr : null,
          ),
          if (mostrarGestion) const SizedBox(height: AppSpacing.sm),
        ],
        if (mostrarGestion)
          _BotonGestionSolicitud(
            procesando: gestionando,
            esEliminar: detalle.esEliminar,
            habilitado: detalle.accionHabilitada,
            onAccion: onGestionar,
          ),
      ],
    );
  }
}

class _BotonGestionSolicitud extends StatelessWidget {
  final bool procesando;
  final bool esEliminar;
  final bool habilitado;
  final VoidCallback onAccion;

  const _BotonGestionSolicitud({
    required this.procesando,
    required this.esEliminar,
    required this.habilitado,
    required this.onAccion,
  });

  @override
  Widget build(BuildContext context) {
    final puedePulsar = habilitado && !procesando;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: puedePulsar ? onAccion : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.actionRed,
          disabledForegroundColor: AppColors.neutralGrey,
          side: BorderSide(
            color: puedePulsar
                ? AppColors.actionRed
                : AppColors.neutralGrey.withValues(alpha: 0.5),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        ),
        icon: procesando
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(esEliminar ? Icons.delete_outline : Icons.cancel_outlined),
        label: Text(
          procesando
              ? (esEliminar ? 'Eliminando...' : 'Cancelando...')
              : (esEliminar ? 'Eliminar solicitud' : 'Cancelar solicitud'),
        ),
      ),
    );
  }
}

class _AvisoInformativo extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String mensaje;

  const _AvisoInformativo({
    required this.icono,
    required this.color,
    required this.mensaje,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              mensaje,
              style: TextStyle(fontSize: 13, color: color, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonEnviarQr extends StatelessWidget {
  final bool enviando;
  final bool habilitado;
  final String textoBoton;
  final VoidCallback? onPressed;

  const _BotonEnviarQr({
    required this.enviando,
    required this.habilitado,
    required this.textoBoton,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: enviando || !habilitado ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryCoral,
          foregroundColor: AppColors.baseSurface,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
        icon: enviando
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.baseSurface,
          ),
        )
            : const Icon(Icons.send_rounded),
        label: Text(
          enviando ? 'Enviando QR...' : textoBoton,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _AvisoQrAutorizado extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _AvisoEstado(
      icono: Icons.qr_code_2_rounded,
      titulo: 'Solicitud autorizada',
      mensaje:
      'La visita fue autorizada. Puedes enviar el pase QR al visitante desde el botón inferior.',
      color: AppColors.successGreen,
    );
  }
}

class _AvisoPendiente extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _AvisoEstado(
      icono: Icons.pending_actions_rounded,
      titulo: 'Solicitud pendiente',
      mensaje:
      'La solicitud aún está esperando revisión por parte del autorizador.',
      color: AppColors.warningOrange,
    );
  }
}

class _AvisoRechazada extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _AvisoEstado(
      icono: Icons.cancel_outlined,
      titulo: 'Solicitud rechazada',
      mensaje:
      'La solicitud fue rechazada. Revisa los datos o contacta al área correspondiente.',
      color: AppColors.actionRed,
    );
  }
}

class _AvisoCancelada extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _AvisoEstado(
      icono: Icons.block_outlined,
      titulo: 'Solicitud cancelada',
      mensaje:
      'La solicitud fue cancelada y ya no se encuentra activa para acceso.',
      color: AppColors.actionRed,
    );
  }
}

class _AvisoEstado extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final Color color;

  const _AvisoEstado({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(
          color: color.withOpacity(0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: color,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  mensaje,
                  style: const TextStyle(
                    color: AppColors.headingDark,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}