// =============================================================================

// Company     : OMEGA

// Project     : ACC — Access and Visit Management System

// File        : cancel_visit_dialog.dart

// Created on  : 23/05/2026

// Created by  : Omega Company Team

// Reviewed by : Pending QA

// Description : Cancel visit confirmation dialog (RF-015).

// Changelog   :

//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)

// =============================================================================



import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

import '../../../../core/constants/app_spacing.dart';

import '../../../../core/constants/app_strings.dart';



class CancelVisitDialog extends StatelessWidget {

  final bool qrYaEnviado;



  const CancelVisitDialog({

    super.key,

    this.qrYaEnviado = false,

  });



  static Future<bool?> mostrar(

    BuildContext context, {

    bool qrYaEnviado = false,

  }) {

    return showDialog<bool>(

      context: context,

      builder: (_) => CancelVisitDialog(qrYaEnviado: qrYaEnviado),

    );

  }



  @override

  Widget build(BuildContext context) {

    final mensaje = qrYaEnviado

        ? '¿Desea cancelar esta solicitud? Aunque ya se envió el pase QR al visitante, '

            'se notificará por correo la cancelación de la visita (igual que en la web).'

        : '¿Desea cancelar esta solicitud? Se notificará al visitante por correo.';



    return AlertDialog(

      backgroundColor: AppColors.baseSurface,

      shape: RoundedRectangleBorder(

        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),

      ),

      title: const Text(

        'Cancelar solicitud',

        style: TextStyle(

          color: AppColors.deepNavy,

          fontWeight: FontWeight.w600,

        ),

      ),

      content: Text(

        mensaje,

        style: const TextStyle(color: AppColors.onyxGrey),

      ),

      actions: [

        TextButton(

          onPressed: () => Navigator.pop(context, false),

          child: const Text(

            AppStrings.botonCancelar,

            style: TextStyle(color: AppColors.headingDark),

          ),

        ),

        ElevatedButton(

          onPressed: () => Navigator.pop(context, true),

          style: ElevatedButton.styleFrom(

            backgroundColor: AppColors.actionRed,

            foregroundColor: AppColors.baseSurface,

            shape: RoundedRectangleBorder(

              borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),

            ),

          ),

          child: const Text('Cancelar solicitud'),

        ),

      ],

    );

  }

}

