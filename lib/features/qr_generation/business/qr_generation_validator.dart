// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_generation_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR send/renew validation rules.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/constants/app_strings.dart';
import '../../visit_request/business/qr_envio_visita_rules.dart';
import '../data/qr_generation_model.dart';

class QrGenerationValidator {
  QrGenerationValidator._();

  // Valida que se pueda reenviar el QR
  static void validarReenvio(QrGenerationModel qr) {
    if (!qr.puedeReenviar) {
      throw const ValidationException(
        mensaje: AppStrings.limiteReenvios,
      );
    }
  }

  /// Validates that the request allows QR send (not QR record state).
  static void validarEnvioQrSolicitud({
    required int idEstadoSolicitud,
    required String estadoNombre,
    required DateTime fechaVisita,
  }) {
    if (!QrEnvioVisitaRules.puedeMostrarEnvioQr(
      idEstadoSolicitud: idEstadoSolicitud,
      estado: estadoNombre,
      fechaVisita: fechaVisita,
    )) {
      final id = FlujoAccesoEstados.resolverIdEstado(
        idEstadoSolicitud: idEstadoSolicitud,
        estadoNombre: estadoNombre,
      );
      if (QrEnvioVisitaRules.diaEncuentroPasado(fechaVisita)) {
        throw const ValidationException(
          mensaje:
              'No se puede enviar el QR: la fecha del encuentro ya pasó.',
        );
      }
      if (id == FlujoAccesoEstados.finalizada) {
        throw const ValidationException(
          mensaje: 'La visita ya finalizó; no se puede enviar el QR.',
        );
      }
      throw const ValidationException(
        mensaje: 'La solicitud debe estar autorizada para enviar el QR.',
      );
    }
  }

  @Deprecated('Usar validarEnvioQrSolicitud con estado de la solicitud')
  static void validarEstadoAutorizado(String estado) {
    if (FlujoAccesoEstados.resolverIdEstado(estadoNombre: estado) !=
        FlujoAccesoEstados.autorizada) {
      throw const ValidationException(
        mensaje: 'La solicitud debe estar autorizada para enviar el QR.',
      );
    }
  }
}