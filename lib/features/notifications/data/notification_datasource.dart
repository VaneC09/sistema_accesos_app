// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_datasource.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Notifications API data source.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'notification_repository.dart';
import 'notificaciones_pagina.dart';
import 'notification_model.dart';

class NotificationDatasource {
  final NotificationRepository _repository;

  NotificationDatasource({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository();

  Future<NotificacionesPagina> obtenerPagina({
    int pagina = 1,
    int porPagina = 20,
  }) =>
      _repository.obtenerPagina(pagina: pagina, porPagina: porPagina);

  Future<List<NotificationModel>> obtenerNotificaciones() =>
      _repository.obtenerTodas();
}
