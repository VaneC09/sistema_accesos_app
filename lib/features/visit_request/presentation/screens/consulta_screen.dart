// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : consulta_screen.dart
// Created on  : 28/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Walk-in consultation registration screen (RF-014).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/catalog/edificios_catalog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/validators/correo_visitante_validator.dart';
import '../../../../core/widgets/edificio_autocomplete_field.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../dialogs/error_usuario_dialog.dart';
import '../dialogs/exclusion_visitante_dialog.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_form_layout_widget.dart';
import '../../../../core/widgets/app_section_title_widget.dart';
import '../../../../core/widgets/primary_button_widget.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/presentation/mixins/vigilante_session_mixin.dart';
import '../../bloc/consulta_bloc.dart';
import '../../data/consulta_model.dart';
import '../../data/consulta_repository.dart';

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

  void _onEnviar() {
    registrarActividad(context);
    if (!_formKey.currentState!.validate()) return;

    if (!EdificiosCatalog.esLugarConsultaValido(_lugarSeleccionado)) {
      AppFeedback.error(
        context,
        'Para consulta solo: Edificio B o C-2 (Centro de Información / D.A.)',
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
                    valor: EdificiosCatalog.etiquetaUi(resultado.lugarDestino),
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
            mostrarDialogoErrorUsuario(context, mensaje: state.mensaje);
          }
          context.read<ConsultaBloc>().add(ConsultaReset());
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
        body: BlocBuilder<ConsultaBloc, ConsultaState>(
          builder: (context, state) {
            if (state is ConsultaLoading) {
              return const LoadingWidget(
                mensaje: 'Registrando visita de consulta...',
              );
            }

            return AppFormLayoutWidget(
              formKey: _formKey,
              mostrarTarjeta: false,
              children: [
                const AppSectionTitleWidget(
                  titulo: 'Datos del visitante',
                  subtitulo:
                      'Registro espontáneo de consulta. Solo edificios B o C-2.',
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.spaceSm),
                  decoration: BoxDecoration(
                    color: AppColors.cloudBlue.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusMedium,
                    ),
                    border: Border.all(color: AppColors.headingSky),
                  ),
                  child: const Text(
                    'Se generará un QR para entrada y salida del campus.',
                    style: TextStyle(color: AppColors.steelBlue),
                  ),
                ),
                const SizedBox(height: AppSpacing.separacionSecciones),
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
                      return CorreoVisitanteValidator.mensajeFormato;
                    }
                    return CorreoVisitanteValidator.validarFormulario(value);
                  },
                ),
                const SizedBox(height: AppSpacing.separacionCampos),
                EdificioAutocompleteField(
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