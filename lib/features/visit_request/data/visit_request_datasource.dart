// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_request_datasource.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit request API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/utils/api_response_helper.dart';
import 'visit_cancellation_result.dart';
import 'visit_request_model.dart';

class VisitRequestDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'VISIT_REQUEST_DATASOURCE';

  VisitRequestDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Future<VisitRequestModel> crearSolicitud(VisitRequestModel solicitud) async {
    AppLogger.info(_modulo, 'Creando solicitud de visita');

    final respuesta = await _apiClient.post(
      '/solicitudes',
      datos: solicitud.toJson(),
    );

    final data = respuesta.data as Map<String, dynamic>;
    final solicitudJson = data['data'] as Map<String, dynamic>;

    return VisitRequestModel.fromJson(solicitudJson);
  }

  Future<List<VisitRequestModel>> obtenerMisSolicitudes({
    String? estado,
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) async {
    final parametros = <String, dynamic>{};

    if (estado != null) parametros['estado'] = estado;
    if (fechaInicio != null) {
      parametros['fecha_inicio'] = fechaInicio.toIso8601String();
    }
    if (fechaFin != null) {
      parametros['fecha_fin'] = fechaFin.toIso8601String();
    }

    final respuesta = await _apiClient.get(
      '/solicitudes',
      parametros: parametros,
    );

    final lista = ApiResponseHelper.parsePaginatedItems(respuesta.data);

    return lista.map(VisitRequestModel.fromJson).toList();
  }

  Future<VisitRequestModel> obtenerDetalle(int idSolicitud) async {
    final respuesta = await _apiClient.get('/solicitudes/$idSolicitud');

    final data = respuesta.data as Map<String, dynamic>;
    final solicitudJson = data['data'] as Map<String, dynamic>;

    return VisitRequestModel.fromJson(solicitudJson);
  }

  Future<VisitCancellationResult> cancelarSolicitud(int idSolicitud) async {
    AppLogger.info(_modulo, 'Cancelando solicitud: $idSolicitud');

    final respuesta = await _apiClient.post('/solicitudes/$idSolicitud/cancelar');

    return _parsearCancelacion(respuesta.data);
  }

  Future<String> eliminarSolicitud(int idSolicitud) async {
    AppLogger.info(_modulo, 'Eliminando solicitud: $idSolicitud');

    final respuesta = await _apiClient.delete('/solicitudes/$idSolicitud');

    return ApiResponseHelper.extraerMensaje(
      respuesta.data,
      fallback: 'Solicitud eliminada correctamente.',
    );
  }

  Future<String> enviarQr(int idSolicitud) async {
    AppLogger.info(_modulo, 'Enviando QR de solicitud: $idSolicitud');

    final respuesta = await _apiClient.post(
      '/solicitudes/$idSolicitud/enviar-qr',
    );

    return ApiResponseHelper.extraerMensaje(
      respuesta.data,
      fallback: 'QR enviado correctamente al visitante.',
    );
  }

  Future<String> reenviarQr(int idSolicitud) async {
    final respuesta = await _apiClient.post(
      '/solicitudes/$idSolicitud/reenviar-qr',
    );
    return ApiResponseHelper.extraerMensaje(
      respuesta.data,
      fallback: 'QR reenviado correctamente al visitante.',
    );
  }

  Future<void> extenderQr(
    int idSolicitud, {
    int minutosExtra = 30,
  }) async {
    await _apiClient.post(
      '/solicitudes/$idSolicitud/extender-qr',
      datos: {'minutos_extra': minutosExtra},
    );
  }

  VisitCancellationResult _parsearCancelacion(dynamic payload) {
    AppLogger.info(_modulo, 'Respuesta cancelar: $payload');

    if (payload is! Map) {
      throw const AppException(
        modulo: _modulo,
        mensaje: 'Respuesta inválida al cancelar la solicitud.',
      );
    }

    final map = Map<String, dynamic>.from(payload);
    final mensajeApi = ApiResponseHelper.extraerMensaje(
      map,
      fallback: 'Solicitud cancelada correctamente.',
    );
    final data = map['data'];
    final dataMap = data is Map
        ? Map<String, dynamic>.from(data)
        : null;

    if (map.containsKey('correos_enviados') && map.containsKey('visitantes_total')) {
      final enviadosRaiz = _entero(map['correos_enviados']);
      final totalRaiz = _entero(map['visitantes_total']);
      AppLogger.info(
        _modulo,
        'Correo de cancelación (raíz API): $enviadosRaiz de $totalRaiz visitante(s)',
      );
      return VisitCancellationResult(
        mensajeApi: mensajeApi,
        correosEnviados: enviadosRaiz,
        visitantesTotal: totalRaiz,
      );
    }

    if (dataMap != null && dataMap.containsKey('correos_enviados')) {
      final enviados = _entero(dataMap['correos_enviados']);
      final total = _entero(dataMap['visitantes_total']);
      if (total == 0) {
        final calculado = _contarVisitantesConCorreo(dataMap);
        return VisitCancellationResult(
          mensajeApi: mensajeApi,
          correosEnviados: enviados,
          visitantesTotal: calculado,
        );
      }
      AppLogger.info(
        _modulo,
        'Correo de cancelación: $enviados de $total visitante(s)',
      );
      return VisitCancellationResult(
        mensajeApi: mensajeApi,
        correosEnviados: enviados,
        visitantesTotal: total,
      );
    }

    final visitantesTotal = _contarVisitantesConCorreo(dataMap);
    final correoCancelacion = _boolFlag(map['correo_cancelacion']) ||
        _boolFlag(dataMap?['correo_cancelacion']);

    if (correoCancelacion) {
      AppLogger.info(
        _modulo,
        'Correo de cancelación confirmado por API (como en web)',
      );
      return VisitCancellationResult(
        mensajeApi: mensajeApi,
        correosEnviados: visitantesTotal > 0 ? visitantesTotal : 1,
        visitantesTotal: visitantesTotal,
      );
    }

    return VisitCancellationResult(
      mensajeApi: mensajeApi,
      correosEnviados: 0,
      visitantesTotal: visitantesTotal,
    );
  }

  int _contarVisitantesConCorreo(Map<String, dynamic>? data) {
    if (data == null) return 0;

    final visitantes = data['visitantes'];
    if (visitantes is List) {
      var conCorreo = 0;
      for (final item in visitantes) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final correo = map['correo_personal'] ??
            map['correo'] ??
            map['email'];
        if (correo != null && correo.toString().trim().isNotEmpty) {
          conCorreo++;
        }
      }
      if (conCorreo > 0) return conCorreo;
    }

    return _entero(data['numero_visitantes']);
  }

  bool _boolFlag(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final texto = value?.toString().trim().toLowerCase();
    return texto == 'true' || texto == '1';
  }

  int _entero(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}