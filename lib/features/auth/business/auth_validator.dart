// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : auth_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Auth business validation (RF-009, RF-010).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exceptions.dart';

class AuthValidator {
  AuthValidator._();

  // Valida campos de login institucional — SIN CAMBIOS
  static void validarLogin(String usuario, String contrasena) {
    if (usuario.isEmpty || contrasena.isEmpty) {
      throw const ValidationException(
        mensaje: AppStrings.errorCamposVacios,
      );
    }

    if (!usuario.endsWith(AppConfig.dominioInstitucional)) {
      throw const ValidationException(
        mensaje: AppStrings.errorDominioInvalido,
      );
    }
  }

  /// Validates phone (10 digits) and guard area.
  static void validarLoginVigilante(String telefono, String area) {
    if (telefono.trim().isEmpty) {
      throw const ValidationException(
        mensaje: 'Ingresa tu número de teléfono',
      );
    }

    // Ensures exactly 10 numeric digits on a single line
    if (!RegExp(r'^\d{10}$').hasMatch(telefono.trim())) {
      throw const ValidationException(
        mensaje: 'El teléfono debe tener exactamente 10 dígitos',
      );
    }

    if (area.trim().isEmpty) {
      throw const ValidationException(
        mensaje: 'Selecciona tu área',
      );
    }
  }

  // Resolves role from SAM data — unchanged
  static String determinarRol({
    required String puesto,
    required int idDepartamento,
  }) {
    // Materials department ID in SAM
    const int idRecursosMateriales = 5;

    final puestoLower = puesto.toLowerCase();

    if (puestoLower.contains('jefe') ||
        puestoLower.contains('director') ||
        puestoLower.contains('subdirector')) {
      return 'jefe';
    }

    if (idDepartamento == idRecursosMateriales) {
      return 'recursos_materiales';
    }

    return 'empleado';
  }
}