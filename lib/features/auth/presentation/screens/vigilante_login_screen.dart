// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : vigilante_login_screen.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Security guard login screen (MPF §7.1.5).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth_bloc.dart';
import '../../presentation/widgets/auth_header_widget.dart';
import '../../presentation/screens/home_screen.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_form_layout_widget.dart';
import '../../../../core/widgets/primary_button_widget.dart';
import 'phone_resolver.dart';

class VigilanteLoginScreen extends StatefulWidget {
  const VigilanteLoginScreen({super.key});

  @override
  State<VigilanteLoginScreen> createState() => _VigilanteLoginScreenState();
}

class _VigilanteLoginScreenState extends State<VigilanteLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _telefonoController = TextEditingController();

  String _areaSeleccionada = '';
  bool _buscandoNumero = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pedirNumeroSIM());
  }

  @override
  void dispose() {
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _pedirNumeroSIM() async {
    setState(() => _buscandoNumero = true);
    try {
      final result = await PhoneResolver.resolver();
      if (!mounted) return;

      if (result.status == PhoneResolveStatus.success) {
        setState(() {
          _telefonoController.text = result.numero;
        });
      } else if (result.status == PhoneResolveStatus.permissionDenied) {
        AppFeedback.error(
          context,
          'No se pudo leer el número de su SIM. Ingrésalo manualmente.',
        );
      }
    } finally {
      if (mounted) setState(() => _buscandoNumero = false);
    }
  }

  String? _validarTelefono(String? value) {
    final tel = value?.trim() ?? '';
    if (tel.isEmpty) return 'Ingresa tu número de teléfono';
    if (tel.length != 10) return 'El teléfono debe tener 10 dígitos';
    if (!RegExp(r'^\d{10}$').hasMatch(tel)) return 'Solo números';
    return null;
  }

  String? _validarArea(String? value) {
    if (value == null || value.isEmpty) return 'Selecciona tu área';
    return null;
  }

  void _onAccesoPressed() {
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
          LoginVigilante(
            telefono: _telefonoController.text.trim(),
            area: _areaSeleccionada,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.baseSurface,
      appBar: AppBar(
        backgroundColor: AppColors.baseSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.headingDark,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (state is AuthError) {
            AppFeedback.error(context, state.mensaje);
          } else if (state is AuthUnauthenticated && state.motivo != null) {
            AppFeedback.error(context, state.motivo!.mensajeUsuario);
          }
        },
        child: AppFormLayoutWidget(
          formKey: _formKey,
          mostrarTarjeta: true,
          children: [
            const AuthHeaderWidget(
              icono: Icons.security_rounded,
              titulo: AppStrings.tituloVigilante,
              subtitulo: AppStrings.subtituloVigilante,
            ),
            const SizedBox(height: AppSpacing.separacionSecciones),
            TextFormField(
              controller: _telefonoController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: AppStrings.campoTelefono,
                hintText: AppStrings.hintTelefono,
                counterText: '',
                prefixIcon: const Icon(Icons.phone_outlined),
                suffixIcon: _buscandoNumero
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: 'Usar número de mi SIM',
                        icon: const Icon(Icons.sim_card_outlined),
                        onPressed: _pedirNumeroSIM,
                      ),
              ),
              validator: _validarTelefono,
            ),
            const SizedBox(height: AppSpacing.separacionCampos),
            DropdownButtonFormField<String>(
              value: _areaSeleccionada.isEmpty ? null : _areaSeleccionada,
              decoration: const InputDecoration(
                labelText: AppStrings.campoArea,
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              hint: const Text('Selecciona tu área'),
              isExpanded: true,
              items: AppConfig.areasVigilante
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (v) => setState(() => _areaSeleccionada = v ?? ''),
              validator: _validarArea,
            ),
            const SizedBox(height: AppSpacing.separacionAntesAcciones),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) => PrimaryButtonWidget(
                texto: AppStrings.botonRegistrarAcceso,
                cargando: state is AuthLoading,
                onPressed: _onAccesoPressed,
              ),
            ),
            const SizedBox(height: AppSpacing.paddingFinalFormulario),
          ],
        ),
      ),
    );
  }
}
