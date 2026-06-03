// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_datasource.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Notifications API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import 'notification_repository.dart';
import 'notifications_page.dart';
import 'notification_model.dart';

class NotificationDatasource {
  final NotificationRepository _repository;

  NotificationDatasource({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository();

  Future<NotificationsPage> obtenerPagina({
    int pagina = 1,
    int porPagina = 20,
  }) =>
      _repository.obtenerPagina(pagina: pagina, porPagina: porPagina);

  Future<List<NotificationModel>> obtenerNotificaciones() =>
      _repository.obtenerTodas();
}
