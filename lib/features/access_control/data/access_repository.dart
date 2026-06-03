// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : access_repository.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Access control repository.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/business/flujo_acceso_estados.dart';
import '../business/access_registration_handler.dart';
import '../business/qr_scan_mensajes.dart';
import 'access_datasource.dart';
import 'access_model.dart';

class AccessRepository {
  final AccessDatasource _datasource;
  static const String _modulo = 'ACCESS_REPOSITORY';

  AccessRepository({AccessDatasource? datasource})
      : _datasource = datasource ?? AccessDatasource();

  Future<QrScanResultModel> escanearQr({
    required String codigoQr,
    required String telefono,
    required String area,
  }) async {
    try {
      final resultado = await _datasource.escanearQr(
        codigoQr: codigoQr,
        telefono: telefono,
        area: area,
      );
      return _completarRegistroSiAplica(
        resultado,
        telefono: telefono,
        area: area,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al escanear QR: $e');
      throw const ServerException(
        mensaje: 'No fue posible validar el QR. Intente nuevamente',
      );
    }
  }

  Future<QrScanResultModel> registroManual({
    required String codigoNumerico,
    required String telefono,
    required String area,
  }) async {
    try {
      final resultado = await _datasource.registroManual(
        codigoNumerico: codigoNumerico,
        telefono: telefono,
        area: area,
      );
      return _completarRegistroSiAplica(
        resultado,
        telefono: telefono,
        area: area,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error en registro manual: $e');
      throw const ServerException(
        mensaje: 'No fue posible registrar el acceso. Intente nuevamente',
      );
    }
  }

  /// When /escanear validated QR and visitor but persist failed, records
  /// via dedicated route (/entrada or /salida) without re-validating.
  Future<QrScanResultModel> _completarRegistroSiAplica(
    QrScanResultModel resultado, {
    required String telefono,
    required String area,
  }) async {
    if (resultado.esEvento) {
      return resultado;
    }

    if (!AccessRegistrationHandler.puedeRecuperarRegistro(resultado)) {
      return resultado;
    }

    AccessRegistrationHandler.logFalloEscanear(resultado);
    final accion = resultado.accionDisponible.toLowerCase();

    try {
      Map<String, dynamic>? respuestaExtra;
      if (accion == 'salida') {
        respuestaExtra = await _datasource.registrarSalida(
          idQr: resultado.idQr,
          telefono: telefono,
          area: area,
        );
      } else {
        respuestaExtra = await _datasource.registrarEntrada(
          idQr: resultado.idQr,
          telefono: telefono,
          area: area,
        );
      }

      AccessRegistrationHandler.logRecuperacionExitosa(accion, resultado.idQr);

      final autocompletados =
          (respuestaExtra?['estados_autocompletados'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              resultado.estadosAutocompletados;

      final recuperado = resultado.copyWith(
        accesoConcedido: true,
        clearMotivoRechazo: true,
        accionRegistrada: accion,
        estadosAutocompletados: autocompletados,
        idEstadoSolicitud: accion == 'salida'
            ? FlujoAccesoEstados.finalizada
            : FlujoAccesoEstados.enInstitucion,
        estadoSolicitud: accion == 'salida'
            ? FlujoAccesoEstados.nombreFinalizada
            : FlujoAccesoEstados.nombreEnInstitucion,
      );

      return recuperado.copyWith(
        mensajeRegistro: QrScanMensajes.tituloExito(recuperado),
      );
    } on AppException catch (e) {
      AccessRegistrationHandler.logRecuperacionFallida(e);
      return resultado.copyWith(
        motivoRechazo: AppStrings.errorRegistroAccesoRecuperacion,
      );
    } catch (e) {
      AccessRegistrationHandler.logRecuperacionFallida(e);
      return resultado.copyWith(
        motivoRechazo: AppStrings.errorRegistroAccesoRecuperacion,
      );
    }
  }

  Future<List<VisitaHoyModel>> obtenerVisitasHoy({
    required String telefono,
  }) async {
    try {
      return await _datasource.obtenerVisitasHoy(telefono: telefono);
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener visitas: $e');
      throw const ServerException(
        mensaje: 'No fue posible obtener las visitas. Intente nuevamente',
      );
    }
  }

  Future<void> registrarEntrada({
    required int idQr,
    required String telefono,
    required String area,
  }) async {
    try {
      await _datasource.registrarEntrada(
        idQr: idQr,
        telefono: telefono,
        area: area,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al registrar entrada: $e');
      throw const ServerException(
        mensaje: 'No fue posible registrar la entrada',
      );
    }
  }

  Future<void> registrarSalida({
    required int idQr,
    required String telefono,
    required String area,
  }) async {
    try {
      await _datasource.registrarSalida(
        idQr: idQr,
        telefono: telefono,
        area: area,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al registrar salida: $e');
      throw const ServerException(
        mensaje: 'No fue posible registrar la salida',
      );
    }
  }
}
