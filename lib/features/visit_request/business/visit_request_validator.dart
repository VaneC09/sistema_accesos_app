// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_request_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit request business validation.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/validators/visitor_email_validator.dart';

class VisitRequestValidator {
  VisitRequestValidator._();

  // Validates visitor name
  static void validarNombre(String nombre) {
    if (nombre.trim().length < 2) {
      throw const ValidationException(
        mensaje: AppStrings.errorNombreMinimo,
      );
    }
  }

  // Validates visitor personal email (not institutional)
  static void validarCorreo(String correo) {
    final mensaje = VisitorEmailValidator.validarFormulario(correo);
    if (mensaje != null) {
      throw ValidationException(mensaje: mensaje);
    }
  }

  // Validates no duplicate emails in group
  static void validarCorreosDuplicados(List<String> correos) {
    final unicos = correos.toSet();
    if (unicos.length != correos.length) {
      throw const ValidationException(
        mensaje: AppStrings.errorCorreoDuplicado,
      );
    }
  }

  // Validates visit date is not in the past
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


  // Validates complete visit request fields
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