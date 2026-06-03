// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_generation_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR send/renew validation rules.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/business/access_flow_states.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/constants/app_strings.dart';
import '../../visit_request/business/visit_qr_send_rules.dart';
import '../data/qr_generation_model.dart';

class QrGenerationValidator {
  QrGenerationValidator._();

  // Validates that QR resend is allowed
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
    if (!VisitQrSendRules.puedeMostrarEnvioQr(
      idEstadoSolicitud: idEstadoSolicitud,
      estado: estadoNombre,
      fechaVisita: fechaVisita,
    )) {
      final id = AccessFlowStates.resolverIdEstado(
        idEstadoSolicitud: idEstadoSolicitud,
        estadoNombre: estadoNombre,
      );
      if (VisitQrSendRules.diaEncuentroPasado(fechaVisita)) {
        throw const ValidationException(
          mensaje:
              'No se puede enviar el QR: la fecha del encuentro ya pasó.',
        );
      }
      if (id == AccessFlowStates.finalizada) {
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
    if (AccessFlowStates.resolverIdEstado(estadoNombre: estado) !=
        AccessFlowStates.autorizada) {
      throw const ValidationException(
        mensaje: 'La solicitud debe estar autorizada para enviar el QR.',
      );
    }
  }
}