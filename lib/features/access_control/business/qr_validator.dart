// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_validator.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : QR validation for access control.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/errors/app_exceptions.dart';

class QrValidator {
  QrValidator._();

  static void validarCodigoQr(String codigo) {
    final limpio = codigo.trim().toUpperCase();
    if (limpio.isEmpty) {
      throw const ValidationException(mensaje: 'Código QR vacío');
    }
    if (!_esCodigoQrValido(limpio)) {
      throw const ValidationException(
        mensaje: 'El código QR no es válido para este sistema',
      );
    }
  }

  static void validarCodigoNumerico(String codigo) {
    final limpio = codigo.trim().toUpperCase();
    if (limpio.isEmpty) {
      throw const ValidationException(mensaje: 'Ingresa el código QR');
    }
    if (!_esCodigoQrValido(limpio)) {
      throw const ValidationException(
        mensaje: 'Formato inválido. Ejemplo: VIS-0491-6013 o EVT-0491-6013',
      );
    }
  }

  static bool _esCodigoQrValido(String limpio) {
    return RegExp(r'^(VIS|EVT)-[A-Z0-9]{4}-[A-Z0-9]{4}$').hasMatch(limpio);
  }

  static void validarTelefonoVigilante(String telefono) {
    if (telefono.trim().isEmpty) {
      throw const ValidationException(
        mensaje: 'El teléfono del vigilante es requerido',
      );
    }
  }
}