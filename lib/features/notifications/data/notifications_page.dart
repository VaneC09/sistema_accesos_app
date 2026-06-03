// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notifications_page.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Paginated notifications DTO.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/utils/api_response_helper.dart';
import 'notification_model.dart';

class NotificationsPage {
  final List<NotificationModel> notificaciones;
  final PaginacionLaravel paginacion;

  const NotificationsPage({
    required this.notificaciones,
    required this.paginacion,
  });
}
