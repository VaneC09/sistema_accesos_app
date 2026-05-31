// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : qr_generation_validator.dart
// Módulo    : features/qr_generation/business
// Autor     : Omega Company
// Fecha     : 2026-05-23
// Versión   : 1.0.0
// Descripción: Validaciones de generación QR — RF-021, RF-037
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

  /// Valida que la solicitud permita envío de QR (no el estado del registro QR).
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