// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : access_datasource.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Access control API data source.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/connection/api_client.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/utils/api_response_helper.dart';
import '../business/access_registration_handler.dart';
import 'access_model.dart';

class AccessDatasource {
  final ApiClient _apiClient;
  static const String _modulo = 'ACCESS_DATASOURCE';

  AccessDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  Map<String, dynamic> _payloadVigilante({
    required String telefono,
    required String area,
  }) {
    final tel = telefono.trim();
    final caseta = area.trim();
    if (tel.length != 10) {
      throw const ValidationException(
        mensaje: 'El teléfono del vigilante debe tener 10 dígitos',
      );
    }
    if (caseta.isEmpty) {
      throw const ValidationException(
        mensaje: 'El área del vigilante es requerida',
      );
    }
    return {
      'telefono': tel,
      'area': caseta,
      // Explicit mapping to backend NOT NULL columns
      'telefono_vigilante_entrada': tel,
      'caseta_entrada': caseta,
    };
  }

  Map<String, dynamic> _payloadEscanear({
    required String codigoQr,
    required String telefono,
    required String area,
  }) {
    return {
      'codigo_qr': codigoQr,
      'codigo_numerico':
          AccessRegistrationHandler.extraerCodigoNumerico(codigoQr),
      ..._payloadVigilante(telefono: telefono, area: area),
    };
  }

  QrScanResultModel _parsearResultadoEscanear(dynamic body) {
    final data = ApiResponseHelper.extraerMapa(body);
    return QrScanResultModel.fromJson(data);
  }

  /// Scans a QR code to validate access.
  Future<QrScanResultModel> escanearQr({
    required String codigoQr,
    required String telefono,
    required String area,
  }) async {
    final payload = _payloadEscanear(
        codigoQr: codigoQr,
        telefono: telefono,
        area: area,
      );
    AppLogger.infoDetalle(_modulo, 'Escaneando QR (vigilante)');
    final respuesta = await _apiClient.post(
      '/vigilante/escanear',
      datos: payload,
    );
    AppLogger.infoDetalle(_modulo, 'Respuesta escanear: ${respuesta.statusCode}');
    return _parsearResultadoEscanear(respuesta.data);
  }

  /// Manual entry: same route as scan with VIS-XXXX-XXXX code.
  Future<QrScanResultModel> registroManual({
    required String codigoNumerico,
    required String telefono,
    required String area,
  }) async {
    AppLogger.info(_modulo, 'Registro manual: $codigoNumerico');
    final respuesta = await _apiClient.post(
      '/vigilante/escanear',
      datos: _payloadEscanear(
        codigoQr: codigoNumerico,
        telefono: telefono,
        area: area,
      ),
    );
    AppLogger.infoDetalle(
      _modulo,
      'Respuesta registro manual: ${respuesta.statusCode}',
    );
    return _parsearResultadoEscanear(respuesta.data);
  }

  /// Fetches today scheduled visits list.
  Future<List<VisitaHoyModel>> obtenerVisitasHoy({
    required String telefono,
  }) async {
    AppLogger.info(_modulo, 'Obteniendo visitas del dia');
    final respuesta = await _apiClient.get(
      '/vigilante/visitas-hoy',
      parametros: {'telefono': telefono},
    );

    final lista = ApiResponseHelper.extraerLista(respuesta.data);

    return lista
        .map((v) => VisitaHoyModel.fromJson(v as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>?> _registrarAcceso({
    required String ruta,
    required int idQr,
    required String telefono,
    required String area,
  }) async {
    final payload = {
      'id_qr': idQr,
      ..._payloadVigilante(telefono: telefono, area: area),
      if (ruta.contains('salida')) ...{
        'telefono_vigilante_salida': telefono.trim(),
        'caseta_salida': area.trim(),
      },
    };
    AppLogger.info(
      _modulo,
      'Registrando $ruta — id_qr: $idQr, tel: ${payload['telefono']}',
    );
    try {
      final respuesta = await _apiClient.post(
        ruta,
        datos: payload,
      );
      AppLogger.info(_modulo, 'Respuesta $ruta: ${respuesta.data}');
      final body = respuesta.data;
      if (body is Map<String, dynamic>) {
        final data = body['data'];
        if (data is Map<String, dynamic>) return data;
        return body;
      }
      return null;
    } on AppException catch (e) {
      AppLogger.error(_modulo, 'Error en $ruta (id_qr=$idQr): ${e.mensaje}');
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error inesperado en $ruta (id_qr=$idQr): $e');
      rethrow;
    }
  }

  /// Confirms entry for an already validated visit.
  Future<Map<String, dynamic>?> registrarEntrada({
    required int idQr,
    required String telefono,
    required String area,
  }) async {
    return _registrarAcceso(
      ruta: '/vigilante/entrada',
      idQr: idQr,
      telefono: telefono,
      area: area,
    );
  }

  /// Confirms exit for an already validated visit.
  Future<Map<String, dynamic>?> registrarSalida({
    required int idQr,
    required String telefono,
    required String area,
  }) async {
    return _registrarAcceso(
      ruta: '/vigilante/salida',
      idQr: idQr,
      telefono: telefono,
      area: area,
    );
  }

  /// Notifies host that visitor arrived outside scheduled time.
  Future<void> solicitarExtension({required int idQr}) async {
    if (idQr <= 0) {
      throw const ValidationException(
        mensaje: 'Codigo QR invalido para solicitar extension.',
      );
    }
    AppLogger.info(_modulo, 'Solicitando extensión de tiempo — id_qr: $idQr');
    final respuesta = await _apiClient.post(
      '/vigilante/solicitar-extension',
      datos: {'id_qr': idQr},
    );
    ApiResponseHelper.extraerMensaje(
      respuesta.data,
      fallback: 'Notificacion enviada al anfitrion.',
    );
  }
}
