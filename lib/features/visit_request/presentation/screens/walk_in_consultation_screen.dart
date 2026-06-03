// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : walk_in_consultation_screen.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation registration screen (RF-014).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/catalog/buildings_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/validators/visitor_email_validator.dart';
import '../../../../core/widgets/building_autocomplete_field.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../dialogs/user_error_dialog.dart';
import '../dialogs/visitor_exclusion_dialog.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_form_layout_widget.dart';
import '../../../../core/widgets/primary_button_widget.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/presentation/mixins/guard_session_mixin.dart';
import '../../bloc/consultation_bloc.dart';
import '../../data/consultation_model.dart';
import '../../data/consultation_repository.dart';

class WalkInConsultationScreen extends StatelessWidget {
  const WalkInConsultationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConsultationBloc(
        repository: ConsultationRepository(),
      ),
      child: const _WalkInConsultationView(),
    );
  }
}

class _WalkInConsultationView extends StatefulWidget {
  const _WalkInConsultationView();

  @override
  State<_WalkInConsultationView> createState() => _WalkInConsultationViewState();
}

class _WalkInConsultationViewState extends State<_WalkInConsultationView> with GuardSessionMixin {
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

  void _onEnviar() {
    registrarActividad(context);
    if (!_formKey.currentState!.validate()) return;

    if (!BuildingsCatalog.esLugarConsultaValido(_lugarSeleccionado)) {
      AppFeedback.error(
        context,
        'Para consulta solo: Edificio B o C-2 (Centro de Información / D.A.)',
      );
      return;
    }

    final consulta = ConsultationRequestModel(
      nombreVisitante: _nombreController.text.trim(),
      apellidosVisitante: _apellidosController.text.trim(),
      correoVisitante: _correoController.text.trim(),
      lugarDestino: _lugarSeleccionado,
    );

    context.read<ConsultationBloc>().add(
      ConsultationSubmitted(consulta: consulta),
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
      child: BlocListener<ConsultationBloc, ConsultationState>(
      listener: (context, state) {
        if (state is ConsultationSuccess) {
          final resultado = state.resultado;

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              backgroundColor: AppColors.baseSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              ),
              title: const Text(
                'Visita registrada',
                style: TextStyle(
                  color: AppColors.deepNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Column(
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
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.onyxGrey,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoResultado(
                    etiqueta: 'Visitante',
                    valor: resultado.nombreCompleto,
                  ),
                  _InfoResultado(
                    etiqueta: 'Lugar de encuentro',
                    valor: BuildingsCatalog.etiquetaUi(resultado.lugarDestino),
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
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.neutralGrey,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _limpiarFormulario();
                    context.read<ConsultationBloc>().add(ConsultationReset());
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

        if (state is ConsultationError) {
          if (messageIndicatesExclusion(state.mensaje)) {
            showVisitorExclusionDialog(
              context,
              nombresVisitantes: const [],
              mensaje: state.mensaje,
            );
          } else {
            showUserErrorDialog(context, mensaje: state.mensaje);
          }
          context.read<ConsultationBloc>().add(ConsultationReset());
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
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
        body: BlocBuilder<ConsultationBloc, ConsultationState>(
          builder: (context, state) {
            if (state is ConsultationLoading) {
              return const LoadingWidget(
                mensaje: 'Registrando visita de consulta...',
              );
            }
            return AppFormLayoutWidget(
              formKey: _formKey,
              mostrarTarjeta: false,
              children: [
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
                const SizedBox(height: AppSpacing.separacionCampos),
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
                const SizedBox(height: AppSpacing.separacionCampos),
                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico del visitante',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return VisitorEmailValidator.mensajeFormato;
                    }
                    return VisitorEmailValidator.validarFormulario(value);
                  },
                ),
                const SizedBox(height: AppSpacing.separacionCampos),
                BuildingAutocompleteField(
                  soloConsulta: true,
                  valorSeleccionado: _lugarSeleccionado,
                  onSeleccionado: (valor) {
                    setState(() => _lugarSeleccionado = valor);
                  },
                ),
                const SizedBox(height: AppSpacing.separacionAntesAcciones),
                PrimaryButtonWidget(
                  texto: 'Registrar visita y generar QR',
                  icono: Icons.qr_code_rounded,
                  onPressed: _onEnviar,
                ),
                const SizedBox(height: AppSpacing.paddingFinalFormulario),
              ],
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
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$etiqueta: ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                color: AppColors.onyxGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}