// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : extension_notification_listener.dart
// Created on  : 30/05/2026
// Description : Handles host extension notifications from polling.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../visit_confirmation/presentation/screens/widgets/extension_dialog.dart';
import '../../bloc/notification_bloc.dart';
import '../../data/notification_model.dart';
import '../../data/notification_service.dart';

/// Listens for [NuevaNotificacionRecibida] and shows extension UI for hosts.
class ExtensionNotificationListener extends StatelessWidget {
  final Widget child;

  const ExtensionNotificationListener({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationBloc, NotificationState>(
      listener: (context, state) async {
        if (state is! NuevaNotificacionRecibida) return;

        final notif = state.notificacion;

        if (notif.tipo == TipoNotificacion.extensionTiempoVencido) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notif.mensaje),
                backgroundColor: AppColors.steelBlue,
              ),
            );
          }
          _marcarLeida(context, notif.id);
          return;
        }

        if (notif.tipo != TipoNotificacion.solicitudExtension &&
            notif.tipo != TipoNotificacion.qrExpiradoTolerancia) {
          return;
        }

        await NotificationService.instancia.notificarSolicitudExtension(
          nombreVisitante: notif.nombreVisitante ?? 'Visitante',
          folio: notif.folio ?? _extraerFolio(notif.mensaje),
        );

        if (!context.mounted) return;

        await mostrarDialogoExtension(
          context: context,
          notificacion: notif,
          notificationBloc: context.read<NotificationBloc>(),
        );

        _marcarLeida(context, notif.id);
      },
      child: child,
    );
  }

  void _marcarLeida(BuildContext context, String id) {
    if (id.isEmpty || !context.mounted) return;
    context.read<NotificationBloc>().add(
      MarcarNotificacionLeida(idNotificacion: id),
    );
  }

  static String _extraerFolio(String mensaje) {
    final match = RegExp(r'folio\s+([^\s\.]+)', caseSensitive: false)
        .firstMatch(mensaje);
    return match?.group(1) ?? '—';
  }
}
