// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : authorization_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Authorization validation (RF-019, RF-020).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';

class AuthorizationValidator {
  AuthorizationValidator._();

  static void validarAccionAutorizacion(String estado) {
    if (estado != 'Pendiente') {
      throw const ValidationException(
        mensaje: 'La solicitud ya fue procesada',
      );
    }
  }
}