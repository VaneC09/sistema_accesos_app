// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : login_screen.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : User login screen (RF-009–RF-012).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/auth_bloc.dart';
import '../../presentation/widgets/auth_header_widget.dart';
import '../../presentation/screens/vigilante_login_screen.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_form_layout_widget.dart';
import '../../../../core/widgets/primary_button_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usuarioController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          LoginSubmitted(
            usuario: _usuarioController.text.trim(),
            contrasena: _contrasenaController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.baseSurface,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthBlocked) {
            AppFeedback.error(context, AppStrings.errorAccesoBloqueado);
          }
        },
        child: Center(
          child: AppFormLayoutWidget(
            formKey: _formKey,
            mostrarTarjeta: true,
            children: [
              const AuthHeaderWidget(
                icono: Icons.lock_outline_rounded,
                titulo: AppStrings.tituloApp,
                subtitulo: AppStrings.subtituloLogin,
              ),
              const SizedBox(height: AppSpacing.separacionSecciones),
              TextFormField(
                controller: _usuarioController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: AppStrings.campoUsuario,
                  hintText: AppStrings.hintUsuario,
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa tu usuario institucional';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.separacionCampos),
              TextFormField(
                controller: _contrasenaController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _onLoginPressed(),
                decoration: InputDecoration(
                  labelText: AppStrings.campoContrasena,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Mostrar contraseña'
                        : 'Ocultar contraseña',
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa tu contraseña';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.separacionAntesAcciones),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return PrimaryButtonWidget(
                    texto: AppStrings.botonIniciarSesion,
                    cargando: state is AuthLoading,
                    onPressed: _onLoginPressed,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.separacionCampos),
              SizedBox(
                height: AppSpacing.alturaBoton,
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const VigilanteLoginScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.headingDark,
                    minimumSize: const Size(
                      AppSpacing.minTactil,
                      AppSpacing.minTactil,
                    ),
                  ),
                  icon: const Icon(Icons.security_rounded),
                  label: const Text(AppStrings.botonAccesoVigilante),
                ),
              ),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state is AuthError) {
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.spaceSm),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.spaceSm),
                        decoration: BoxDecoration(
                          color: AppColors.warningOrange.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSmall,
                          ),
                          border: Border.all(color: AppColors.actionRed),
                        ),
                        child: Text(
                          state.mensaje,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: const TextStyle(
                            color: AppColors.actionRed,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: AppSpacing.paddingFinalFormulario),
            ],
          ),
        ),
      ),
    );
  }
}
