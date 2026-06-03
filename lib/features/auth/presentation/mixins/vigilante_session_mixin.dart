// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : vigilante_session_mixin.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Mixin for security guard screens.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/bloc/auth_bloc.dart';
mixin VigilanteSessionMixin<T extends StatefulWidget> on State<T> {
  void registrarActividad(BuildContext context) {
    context.read<AuthBloc>().registrarActividadVigilante();
  }

  /// Shows close reason; navigation is handled globally by [main.dart].
  void escucharSesion(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated && state.motivo != null) {
      final mensaje = state.motivo!.mensajeUsuario;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mensaje,
            style: const TextStyle(color: AppColors.onPrimary),
          ),
          backgroundColor: AppColors.actionRed,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
}