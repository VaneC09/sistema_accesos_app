// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_request_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit request business validation.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/validators/correo_visitante_validator.dart';

class VisitRequestValidator {
  VisitRequestValidator._();

  // Valida nombre del visitante
  static void validarNombre(String nombre) {
    if (nombre.trim().length < 2) {
      throw const ValidationException(
        mensaje: AppStrings.errorNombreMinimo,
      );
    }
  }

  // Valida correo del visitante (personal, no institucional)
  static void validarCorreo(String correo) {
    final mensaje = CorreoVisitanteValidator.validarFormulario(correo);
    if (mensaje != null) {
      throw ValidationException(mensaje: mensaje);
    }
  }

  // Valida que no haya correos duplicados en grupo
  static void validarCorreosDuplicados(List<String> correos) {
    final unicos = correos.toSet();
    if (unicos.length != correos.length) {
      throw const ValidationException(
        mensaje: AppStrings.errorCorreoDuplicado,
      );
    }
  }

  // Valida fecha de visita no sea pasada
  static void validarFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final fechaSoloDia = DateTime(fecha.year, fecha.month, fecha.day);

    if (fechaSoloDia.isBefore(hoy)) {
      throw const ValidationException(
        mensaje: 'La fecha de visita no puede ser anterior a la fecha actual',
      );
    }
  }


  // Valida campos completos de solicitud
  static void validarSolicitud({
    required String lugarDestino,
    required String motivoVisita,
    required DateTime? fechaVisita,
    required String tipoVisita,
  }) {
    if (lugarDestino.trim().isEmpty) {
      throw const ValidationException(
        mensaje: 'Ingrese el lugar destino',
      );
    }
    if (motivoVisita.trim().isEmpty) {
      throw const ValidationException(
        mensaje: 'Ingrese el motivo de la visita',
      );
    }
    if (fechaVisita == null) {
      throw const ValidationException(
        mensaje: AppStrings.errorCamposIncompletos,
      );
    }
    if (tipoVisita.isEmpty) {
      throw const ValidationException(
        mensaje: AppStrings.errorTipoVisita,
      );
    }
    validarFecha(fechaVisita);
  }
}