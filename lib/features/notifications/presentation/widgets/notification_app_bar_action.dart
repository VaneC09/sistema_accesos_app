// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_app_bar_action.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : App bar notification action widget.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../bloc/notification_bloc.dart';
import '../screens/notifications_screen.dart';

class NotificationAppBarAction extends StatelessWidget {
  const NotificationAppBarAction({super.key});

  static int _noLeidas(NotificationState state) {
    if (state is NotificacionesLoaded) return state.noLeidas;
    if (state is NuevaNotificacionRecibida) return state.noLeidas;
    return 0;
  }

  static String _badgeLabel(int count) {
    if (count > 99) return '99+';
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        final count = _noLeidas(state);

        return IconButton(
          tooltip: 'Notificaciones',
          iconSize: 22,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: AppColors.baseSurface,
              ),
              if (count > 0)
                Positioned(
                  top: -2,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    constraints: const BoxConstraints(minWidth: 14),
                    decoration: const BoxDecoration(
                      color: AppColors.actionRed,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _badgeLabel(count),
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
