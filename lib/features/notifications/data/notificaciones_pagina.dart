// =============================================================================
// Resultado paginado de GET /notificaciones (Laravel paginate)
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
