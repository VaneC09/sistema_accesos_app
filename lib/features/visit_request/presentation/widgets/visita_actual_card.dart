// =============================================================================

// Tarjeta de visita actual del solicitante — confirmación rápida

// =============================================================================



import 'package:flutter/material.dart';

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

import '../../business/visita_actual_resolver.dart';



class VisitaActualCard extends StatefulWidget {
  /// Inicio: visita de hoy en curso (autorizada / en camino / en institución…).
  final bool modoHome;

  /// Si es true, muestra un aviso cuando no hay visita activa hoy.
  final bool mostrarMensajeSiVacia;

  const VisitaActualCard({
    super.key,
    this.modoHome = false,
    this.mostrarMensajeSiVacia = false,
  });



  @override

  State<VisitaActualCard> createState() => _VisitaActualCardState();

}



class _VisitaActualCardState extends State<VisitaActualCard> {

  final _confirmationRepository = ConfirmationRepository();

  final _resolver = VisitaActualResolver();



  ConfirmationModel? _visita;

  bool _cargando = true;

  bool _procesando = false;

  String? _error;



  @override

  void initState() {

    super.initState();

    _cargar();

  }



  Future<void> _cargar() async {

    setState(() {

      _cargando = true;

      _error = null;

    });



    try {

      final visita = await _resolver.resolver();

      if (!mounted) return;

      setState(() {

        _visita = visita;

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

      setState(() => _visita = actualizada);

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

      setState(() => _visita = actualizada);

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



  @override

  Widget build(BuildContext context) {

    if (_cargando) {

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



    final visita = _visita;

    if (visita == null || !_debeMostrarVisita(visita)) {
      if (widget.mostrarMensajeSiVacia) {
        return _mensajeSinVisita();
      }
      return const SizedBox.shrink();
    }



    final puedeLlegada = VisitConfirmationRules.puedeConfirmarLlegada(visita);
    final puedeSalida = VisitConfirmationRules.puedeConfirmarSalida(visita);



    return Container(

      margin: const EdgeInsets.fromLTRB(

        AppSpacing.md,

        AppSpacing.md,

        AppSpacing.md,

        0,

      ),

      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(

        color: AppColors.primaryCoral.withValues(alpha: 0.08),

        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),

        border: Border.all(color: AppColors.primaryCoral),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [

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
          else if (_esEnInstitucion(visita))
            const Text(
              AppStrings.esperandoRegistroLlegada,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.steelBlue,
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

  bool _debeMostrarVisita(ConfirmationModel visita) {
    if (!widget.modoHome) return true;
    return VisitConfirmationRules.visitaEnCurso(visita) ||
        _esEnCamino(visita);
  }

  String _etiquetaEstado(ConfirmationModel visita) {
    if (_esEnCamino(visita)) return 'En camino';
    return FlujoAccesoEstados.etiquetaVisitaHoy(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
  }

  static bool _esEnCamino(ConfirmationModel visita) {
    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    if (id == FlujoAccesoEstados.autorizada) return true;
    final nombre = visita.estado.toLowerCase();
    return nombre.contains('autoriz') && visita.horaLlegadaCampus == null;
  }

  static bool _esEnInstitucion(ConfirmationModel visita) {
    final id = FlujoAccesoEstados.resolverIdEstado(
      idEstadoSolicitud: visita.idEstadoSolicitud,
      estadoNombre: visita.estado,
    );
    if (id == FlujoAccesoEstados.enInstitucion) return true;
    return VisitConfirmationRules.puedeConfirmarLlegada(visita);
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

