// =============================================================================
// Fuente de datos de notificaciones — delega en NotificationRepository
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
