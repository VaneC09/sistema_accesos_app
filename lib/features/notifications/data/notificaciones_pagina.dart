// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notificaciones_pagina.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Paginated notifications DTO.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/utils/api_response_helper.dart';
import 'notification_model.dart';

class NotificacionesPagina {
  final List<NotificationModel> notificaciones;
  final PaginacionLaravel paginacion;

  const NotificacionesPagina({
    required this.notificaciones,
    required this.paginacion,
  });
}
