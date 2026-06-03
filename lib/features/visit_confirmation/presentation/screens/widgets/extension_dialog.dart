// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : extension_dialog.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Late arrival extension decision dialog.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/constants/extension_minutes.dart';
import '../../../../notifications/bloc/notification_bloc.dart';
import '../../../../notifications/data/notification_model.dart';

/// Prevents opening two extension dialogs at once (polling + navigation).
class ExtensionDialogGuard {
  ExtensionDialogGuard._();
  static bool visible = false;
}

/// Shows dialog and returns [true] if host authorized, [false] if
/// denied, or [null] if dismissed without decision.
Future<bool?> mostrarDialogoExtension({
  required BuildContext context,
  required NotificationModel notificacion,
  required NotificationBloc notificationBloc,
}) async {
  if (ExtensionDialogGuard.visible) return null;

  ExtensionDialogGuard.visible = true;
  try {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: notificationBloc,
        child: _ExtensionDialog(notificacion: notificacion),
      ),
    );
  } finally {
    ExtensionDialogGuard.visible = false;
  }
}

class _ExtensionDialog extends StatefulWidget {
  final NotificationModel notificacion;

  const _ExtensionDialog({required this.notificacion});

  @override
  State<_ExtensionDialog> createState() => _ExtensionDialogState();
}

class _ExtensionDialogState extends State<_ExtensionDialog> {
  bool _procesando = false;
  int _minutosExtra = kMinutosExtensionDefecto;

  String get _folio {
    final f = widget.notificacion.folio?.trim();
    if (f != null && f.isNotEmpty) return f;
    final match = RegExp(r'folio\s+([^\s\.]+)', caseSensitive: false)
        .firstMatch(widget.notificacion.mensaje);
    return match?.group(1) ?? '—';
  }

  @override
  Widget build(BuildContext context) {
    final nombre = widget.notificacion.nombreVisitante ?? 'el visitante';

    return BlocListener<NotificationBloc, NotificationState>(
      listener: (context, state) {
        if (state is ExtensionQrResultado) {
          if (!mounted) return;
          setState(() => _procesando = false);
          Navigator.of(context).pop(state.exito);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.mensaje),
              backgroundColor:
                  state.exito ? AppColors.successGreen : AppColors.actionRed,
            ),
          );
        }
      },
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        backgroundColor: AppColors.baseSurface,
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryCoral.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.timer_off_rounded,
                  color: AppColors.primaryCoral,
                  size: 40,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Visitante llegó fuera de horario',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$nombre solicita ingreso fuera del horario programado '
                    '(folio $_folio).\n\n'
                    'Tienes 2 minutos para responder. El visitante será '
                    'notificado por correo.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.neutralGrey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                value: _minutosExtra,
                decoration: const InputDecoration(
                  labelText: AppStrings.labelMinutosExtraExtension,
                  prefixIcon: Icon(Icons.timer_rounded),
                ),
                items: kMinutosExtensionOpciones
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,
                        child: Text('$m minutos'),
                      ),
                    )
                    .toList(),
                onChanged: _procesando
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _minutosExtra = value);
                        }
                      },
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _procesando ? null : _autorizar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusMedium,
                      ),
                    ),
                  ),
                  icon: _procesando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.check_circle_rounded),
                  label: Text(
                    _procesando ? 'Procesando...' : 'Autorizar extensión',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _procesando ? null : _denegar,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.actionRed,
                    side: const BorderSide(color: AppColors.actionRed),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusMedium,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.cancel_rounded),
                  label: const Text(
                    'Denegar acceso',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _autorizar() {
    final id = widget.notificacion.idSolicitud;
    if (id == null) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _procesando = true);
    context.read<NotificationBloc>().add(
      AutorizarExtensionQr(
        idSolicitud: id,
        minutosExtra: _minutosExtra,
      ),
    );
  }

  void _denegar() {
    final id = widget.notificacion.idSolicitud;
    if (id == null) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _procesando = true);
    context.read<NotificationBloc>().add(
      DenegarExtensionQr(idSolicitud: id),
    );
  }
}
