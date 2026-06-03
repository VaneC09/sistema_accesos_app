// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_repository.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Notifications repository (Laravel API).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/constants/extension_minutes.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/utils/api_response_helper.dart';
import 'notifications_page.dart';
import 'notification_model.dart';

class NotificationRepository {
  static const String _modulo = 'NOTIFICATION_REPOSITORY';
  final ApiClient _apiClient;

  NotificationRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<NotificationsPage> obtenerPagina({
    int pagina = 1,
    int porPagina = 20,
  }) async {
    try {
      final respuesta = await _apiClient.get(
        '/notificaciones',
        parametros: {
          'page': pagina,
          'per_page': porPagina,
        },
      );

      final lista = ApiResponseHelper.parseMapList(respuesta.data)
          .map(NotificationModel.fromJson)
          .toList();

      final paginacion =
          ApiResponseHelper.extraerPaginacion(respuesta.data);

      return NotificationsPage(
        notificaciones: lista,
        paginacion: paginacion,
      );
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener notificaciones: $e');
      rethrow;
    }
  }

  /// Loads all pages (used for polling and badge).
  Future<List<NotificationModel>> obtenerTodas({
    int porPagina = 20,
  }) async {
    final acumulado = <NotificationModel>[];
    var pagina = 1;
    var hayMas = true;

    while (hayMas) {
      final resultado = await obtenerPagina(
        pagina: pagina,
        porPagina: porPagina,
      );
      acumulado.addAll(resultado.notificaciones);
      hayMas = resultado.paginacion.hayMasPaginas;
      pagina++;
      if (pagina > 20) break;
    }

    return acumulado;
  }

  Future<void> marcarLeida(String idNotificacion) async {
    try {
      await _apiClient.post('/notificaciones/$idNotificacion/leida');
      AppLogger.info(_modulo, 'Notificación $idNotificacion marcada como leída');
    } catch (e) {
      AppLogger.error(_modulo, 'Error al marcar notificación: $e');
      rethrow;
    }
  }

  Future<void> marcarTodasLeidas() async {
    try {
      await _apiClient.post('/notificaciones/todas-leidas');
      AppLogger.info(_modulo, 'Todas las notificaciones marcadas como leídas');
    } catch (e) {
      AppLogger.error(_modulo, 'Error al marcar todas: $e');
      rethrow;
    }
  }

  Future<void> eliminar(String idNotificacion) async {
    try {
      await _apiClient.delete('/notificaciones/$idNotificacion');
      AppLogger.info(_modulo, 'Notificación $idNotificacion eliminada');
    } catch (e) {
      AppLogger.error(_modulo, 'Error al eliminar notificación: $e');
      rethrow;
    }
  }

  Future<void> eliminarTodas() async {
    try {
      await _apiClient.delete('/notificaciones');
      AppLogger.info(_modulo, 'Todas las notificaciones eliminadas');
    } catch (e) {
      AppLogger.error(_modulo, 'Error al eliminar todas: $e');
      rethrow;
    }
  }

  Future<void> extenderQr(
    int idSolicitud, {
    int minutosExtra = kMinutosExtensionDefecto,
  }) async {
    try {
      await _apiClient.post(
        '/solicitudes/$idSolicitud/extender-qr',
        datos: {'minutos_extra': minutosExtra},
      );
      AppLogger.info(_modulo, 'QR extendido para solicitud $idSolicitud');
    } catch (e) {
      AppLogger.error(_modulo, 'Error al extender QR: $e');
      rethrow;
    }
  }

  Future<void> rechazarExtension(int idSolicitud) async {
    try {
      await _apiClient.post('/solicitudes/$idSolicitud/rechazar-extension');
      AppLogger.info(_modulo, 'Extension rechazada solicitud $idSolicitud');
    } catch (e) {
      AppLogger.error(_modulo, 'Error al rechazar extension: $e');
      rethrow;
    }
  }
}

