// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : consulta_screen.dart
// Módulo    : features/visit_request/presentation/screens
// Autor     : Omega Company
// Fecha     : 2026-05-28
// Versión   : 2.1.0
// Descripción: Registro de visita espontánea de consulta para vigilante — RF-014
//              Ahora captura nombre(s), apellidos y envía ambos al backend.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/catalog/edificios_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/validators/correo_visitante_validator.dart';
import '../../../../core/widgets/edificio_autocomplete_field.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/primary_button_widget.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/presentation/mixins/vigilante_session_mixin.dart';
import '../../bloc/consulta_bloc.dart';
import '../../business/visitante_enriquecimiento.dart';
import '../../data/consulta_model.dart';
import '../../data/consulta_repository.dart';
import '../../data/visit_request_model.dart';
import '../dialogs/exclusion_visitante_dialog.dart';

class ConsultaScreen extends StatelessWidget {
  const ConsultaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConsultaBloc(
        repository: ConsultaRepository(),
      ),
      child: const _ConsultaView(),
    );
  }
}

class _ConsultaView extends StatefulWidget {
  const _ConsultaView();

  @override
  State<_ConsultaView> createState() => _ConsultaViewState();
}

class _ConsultaViewState extends State<_ConsultaView> with VigilanteSessionMixin {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _correoController = TextEditingController();

  String _lugarSeleccionado = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      registrarActividad(context);
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  Future<void> _onEnviar() async {
    registrarActividad(context);
    if (!_formKey.currentState!.validate()) return;

    if (!EdificiosCatalog.esLugarConsultaValido(_lugarSeleccionado)) {
      _mostrarErrorConsulta(
        'Seleccione un lugar de la lista: Edificio B (Centro de Información) '
        'o Edificio C-2 (Desarrollo Académico).',
      );
      return;
    }

    final excluidos = await VisitanteEnriquecimiento.nombresEnExclusion(
      visitantes: [
        VisitanteModel(
          nombre: _nombreController.text.trim(),
          apellidos: _apellidosController.text.trim(),
          correo: _correoController.text.trim(),
        ),
      ],
      usarRutaVigilante: true,
    );

    if (!mounted) return;

    if (excluidos.isNotEmpty) {
      mostrarDialogoExclusionVisitante(
        context,
        nombresVisitantes: excluidos,
      );
      return;
    }

    final consulta = ConsultaRequestModel(
      nombreVisitante: _nombreController.text.trim(),
      apellidosVisitante: _apellidosController.text.trim(),
      correoVisitante: _correoController.text.trim(),
      lugarDestino: _lugarSeleccionado,
    );

    context.read<ConsultaBloc>().add(
      ConsultaSubmitted(consulta: consulta),
    );
  }

  void _mostrarErrorConsulta(String mensaje) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.baseSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        title: const Text(
          'No se pudo registrar',
          style: TextStyle(
            color: AppColors.actionRed,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          mensaje,
          softWrap: true,
          style: const TextStyle(
            color: AppColors.onyxGrey,
            fontSize: 14,
            height: 1.35,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _limpiarFormulario() {
    _nombreController.clear();
    _apellidosController.clear();
    _correoController.clear();
    setState(() => _lugarSeleccionado = '');
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          escucharSesion(context, state);
        }
      },
      child: BlocListener<ConsultaBloc, ConsultaState>(
      listener: (context, state) {
        if (state is ConsultaSuccess) {
          final resultado = state.resultado;

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => AlertDialog(
              backgroundColor: AppColors.baseSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              ),
              title: const Text(
                'Visita registrada',
                softWrap: true,
                style: TextStyle(
                  color: AppColors.deepNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SizedBox(
                width: MediaQuery.sizeOf(dialogContext).width * 0.85,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.successGreen,
                        size: 64,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        resultado.mensaje,
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.onyxGrey,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _InfoResultado(
                        etiqueta: 'Visitante',
                        valor: resultado.nombreCompleto,
                      ),
                      _InfoResultado(
                        etiqueta: 'Lugar de encuentro',
                        valor: EdificiosCatalog.etiquetaUi(
                          resultado.lugarDestino,
                        ),
                      ),
                      _InfoResultado(
                        etiqueta: 'Folio',
                        valor: resultado.folio,
                      ),
                      if (resultado.codigoQr.isNotEmpty)
                        _InfoResultado(
                          etiqueta: 'Código QR',
                          valor: resultado.codigoQr,
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'El QR podrá usarse para registrar entrada y salida.',
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.neutralGrey,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _limpiarFormulario();
                    context.read<ConsultaBloc>().add(ConsultaReset());
                  },
                  child: const Text(
                    'Registrar otra',
                    style: TextStyle(color: AppColors.headingDark),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryCoral,
                    foregroundColor: AppColors.baseSurface,
                  ),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
          );
        }

        if (state is ConsultaError) {
          if (mensajeIndicaExclusion(state.mensaje)) {
            mostrarDialogoExclusionVisitante(
              context,
              nombresVisitantes: const [],
              mensaje: state.mensaje,
            );
          } else {
            _mostrarErrorConsulta(state.mensaje);
          }
          context.read<ConsultaBloc>().add(ConsultaReset());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.baseSurface,
        appBar: AppBar(
          backgroundColor: AppColors.primaryCoral,
          title: const Text(
            'Visita de consulta',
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
        body: BlocBuilder<ConsultaBloc, ConsultaState>(
          builder: (context, state) {
            if (state is ConsultaLoading) {
              return const LoadingWidget(
                mensaje: 'Registrando visita de consulta...',
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.headingSky.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMedium,
                        ),
                        border: Border.all(color: AppColors.headingSky),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del visitante',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        final nombre = value?.trim() ?? '';
                        if (nombre.isEmpty) {
                          return 'El nombre es obligatorio';
                        }
                        if (nombre.length < 2) {
                          return 'El nombre debe tener al menos 2 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _apellidosController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Apellidos del visitante',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (value) {
                        final apellidos = value?.trim() ?? '';
                        if (apellidos.isEmpty) {
                          return 'Los apellidos son obligatorios';
                        }
                        if (apellidos.length < 2) {
                          return 'Los apellidos deben tener al menos 2 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico del visitante',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return CorreoVisitanteValidator.mensajeFormato;
                        }
                        return CorreoVisitanteValidator.validarFormulario(
                          value,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    EdificioAutocompleteField(
                      soloConsulta: true,
                      valorSeleccionado: _lugarSeleccionado,
                      onSeleccionado: (valor) {
                        setState(() => _lugarSeleccionado = valor);
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    PrimaryButtonWidget(
                      texto: 'Registrar visita y generar QR',
                      icono: Icons.qr_code_rounded,
                      onPressed: _onEnviar,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      ),
    );
  }
}

class _InfoResultado extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _InfoResultado({
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    if (valor.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            valor,
            softWrap: true,
            style: const TextStyle(
              color: AppColors.onyxGrey,
              fontSize: 14,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}