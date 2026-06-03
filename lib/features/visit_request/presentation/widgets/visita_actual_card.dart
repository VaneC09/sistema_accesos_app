// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visita_actual_card.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Current visit card for home screen.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/catalog/edificios_catalog.dart';

import '../../../../core/constants/app_colors.dart';

import '../../../../core/constants/app_spacing.dart';

import '../../../../core/constants/app_strings.dart';

import '../../../../core/errors/app_exceptions.dart';

import '../../../../core/widgets/loading_widget.dart';

import '../../../../core/widgets/primary_button_widget.dart';

import '../../../../core/business/flujo_acceso_estados.dart';
import '../../../visit_confirmation/data/confirmation_model.dart';

import '../../../visit_confirmation/business/visit_confirmation_rules.dart';
import '../../../visit_confirmation/data/confirmation_repository.dart';
import '../../../notifications/bloc/notification_bloc.dart';
import '../../../notifications/data/notification_model.dart';

import '../../business/visita_actual_resolver.dart';



class VisitaActualCard extends StatefulWidget {
  /// Start: today visit in progress (authorized / en route / on campus…).
  final bool modoHome;

  /// When true, shows notice when there is no active visit today.
  final bool mostrarMensajeSiVacia;

  const VisitaActualCard({
    super.key,
    this.modoHome = false,
    this.mostrarMensajeSiVacia = false,
  });



  @override

  State<VisitaActualCard> createState() => _VisitaActualCardState();

}



class _VisitaActualCardState extends State<VisitaActualCard>
    with WidgetsBindingObserver {

  final _confirmationRepository = ConfirmationRepository();

  final _resolver = VisitaActualResolver();

  List<ConfirmationModel> _visitas = [];

  bool _cargando = true;

  bool _procesando = false;

  String? _error;

  Timer? _refrescoTimer;

  @override

  void initState() {

    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _cargar();

    _refrescoTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted || _procesando) return;
      _cargar(silencioso: true);
    });

  }

  @override

  void dispose() {

    _refrescoTimer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();

  }

  @override

  void didChangeAppLifecycleState(AppLifecycleState state) {

    if (state == AppLifecycleState.resumed && mounted) {

      _cargar();

    }

  }



  Future<void> _cargar({bool silencioso = false}) async {

    if (!silencioso) {
      setState(() {
        _cargando = true;
        _error = null;
      });
    }



    try {

      final visitas = await _resolver.resolverLista();

      if (!mounted) return;

      setState(() {

        _visitas = visitas;

        _cargando = false;

      });

    } on AppException catch (e) {

      if (!mounted) return;

      setState(() {

        _error = e.mensaje;

        _cargando = false;

      });

    } catch (_) {

      if (!mounted) return;

      setState(() {

        _error = 'No fue posible cargar la visita actual';

        _cargando = false;

      });

    }

  }



  Future<void> _confirmarLlegada(ConfirmationModel visita) async {

    setState(() => _procesando = true);

    try {

      final actualizada = await _confirmationRepository.confirmarLlegadaArea(
        visita.idSolicitud,
        visitaActual: visita,
      );

      if (!mounted) return;

      setState(() => _reemplazarVisita(actualizada));

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(AppStrings.exitoConfirmacionLlegada),

          backgroundColor: AppColors.successGreen,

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

          content: Text(AppStrings.errorConfirmacionLlegada),

          backgroundColor: AppColors.actionRed,

        ),

      );

    } finally {

      if (mounted) setState(() => _procesando = false);

    }

  }



  Future<void> _confirmarSalida(ConfirmationModel visita) async {

    setState(() => _procesando = true);

    try {

      final actualizada = await _confirmationRepository.confirmarSalidaArea(
        visita.idSolicitud,
        visitaActual: visita,
      );

      if (!mounted) return;

      setState(() => _reemplazarVisita(actualizada));

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('Salida registrada correctamente'),

          backgroundColor: AppColors.successGreen,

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

          content: Text(AppStrings.errorConfirmacionSalida),

          backgroundColor: AppColors.actionRed,

        ),

      );

    } finally {

      if (mounted) setState(() => _procesando = false);

    }

  }



  void _reemplazarVisita(ConfirmationModel actualizada) {
    _visitas = _visitas
        .map((v) => v.idSolicitud == actualizada.idSolicitud ? actualizada : v)
        .toList();
  }

  void _refrescarSiIngresoVisitante(NotificationState state) {
    if (state is NuevaNotificacionRecibida &&
        state.notificacion.tipo == TipoNotificacion.visitanteIngreso) {
      _cargar();
      return;
    }

    if (state is NotificacionesLoaded) {
      final hayIngreso = state.notificaciones.any(
        (n) => n.tipo == TipoNotificacion.visitanteIngreso && !n.leida,
      );
      if (hayIngreso) _cargar(silencioso: true);
    }
  }

  @override

  Widget build(BuildContext context) {

    return BlocListener<NotificationBloc, NotificationState>(
      listener: (context, state) => _refrescarSiIngresoVisitante(state),
      child: _buildContenido(context),
    );
  }

  Widget _buildContenido(BuildContext context) {

    if (_cargando) {
      if (widget.modoHome) return const SizedBox.shrink();
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: LoadingWidget(mensaje: 'Buscando visita actual...'),
      );
    }



    if (_error != null) {

      return Padding(

        padding: const EdgeInsets.all(AppSpacing.md),

        child: Text(

          _error!,

          style: const TextStyle(color: AppColors.actionRed, fontSize: 13),

        ),

      );

    }



    if (_visitas.isEmpty) {
      if (widget.mostrarMensajeSiVacia) {
        return _mensajeSinVisita();
      }
      return const SizedBox.shrink();
    }

    final visibles = _visitas;

    if (visibles.isEmpty) {
      if (widget.mostrarMensajeSiVacia) {
        return _mensajeSinVisita();
      }
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.modoHome) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  color: AppColors.primaryCoral,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: Text(
                    AppStrings.tituloVisitasHoy,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _procesando ? null : _cargar,
                ),
              ],
            ),
          ),
        ],
        for (var i = 0; i < visibles.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _buildTarjetaVisita(visibles[i], mostrarEncabezado: !widget.modoHome),
        ],
      ],
    );
  }

  Widget _buildTarjetaVisita(
    ConfirmationModel visita, {
    required bool mostrarEncabezado,
  }) {
    final puedeLlegada = VisitConfirmationRules.puedeConfirmarLlegada(visita);
    final puedeSalida = VisitConfirmationRules.puedeConfirmarSalida(visita);

    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.md,
        left: mostrarEncabezado ? AppSpacing.md : 0,
        right: mostrarEncabezado ? AppSpacing.md : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mostrarEncabezado)
            Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  color: AppColors.primaryCoral,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: Text(
                    AppStrings.tituloVisitaActual,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _procesando ? null : _cargar,
                ),
              ],
            ),
          if (visita.folio.isNotEmpty) ...[
            Text(
              'Folio: ${visita.folio}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.neutralGrey,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(
            visita.nombreVisitante,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (visita.lugarDestino.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              EdificiosCatalog.etiquetaUi(visita.lugarDestino),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.steelBlue,
              ),
            ),
          ],
          if (visita.fechaEncuentro != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Hora de encuentro: ${_formatearFechaHora(visita.fechaEncuentro!)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.deepNavy,
              ),
            ),
          ],
          if (visita.horaLlegadaCampus != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Ingreso al campus: ${_formatearFechaHora(visita.horaLlegadaCampus!)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.successGreen,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            'Estado: ${_etiquetaEstado(visita)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.steelBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (puedeLlegada)
            PrimaryButtonWidget(
              texto: AppStrings.botonLlegoConSolicitante,
              icono: Icons.check_circle_outline_rounded,
              onPressed:
                  _procesando ? null : () => _confirmarLlegada(visita),
            )
          else if (puedeSalida)
            PrimaryButtonWidget(
              texto: AppStrings.botonSeDirigeSalida,
              icono: Icons.logout_rounded,
              onPressed:
                  _procesando ? null : () => _confirmarSalida(visita),
            )
          else if (_esEnCamino(visita))
            const Text(
              AppStrings.visitanteEnCamino,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.warningOrange,
              ),
            )
          else
            const Text(
              'Visita en tránsito a salida o finalizada',
              style: TextStyle(color: AppColors.successGreen),
            ),
        ],
      ),
    );
  }

  String _etiquetaEstado(ConfirmationModel visita) {
    if (VisitConfirmationRules.puedeConfirmarLlegada(visita)) {
      return 'En institución — confirme llegada al encuentro';
    }
    if (_esEnCamino(visita)) return 'En camino';
    return FlujoAccesoEstados.etiquetaVisitaHoy(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
  }

  static bool _esEnCamino(ConfirmationModel visita) {
    if (visita.horaLlegadaCampus != null) return false;

    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    if (id == FlujoAccesoEstados.autorizada) return true;

    final nombre = visita.estado.toLowerCase();
    return nombre.contains('autoriz');
  }

  static String _formatearFechaHora(DateTime fecha) {
    final local = fecha.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m/${local.year} $h:$min';
  }

  Widget _mensajeSinVisita() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: AppColors.headingSky),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.steelBlue,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppStrings.mensajeSinVisitaActivaHoy,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.steelBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

