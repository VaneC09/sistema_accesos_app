// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : correo_visitante_validator.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor email validation rules.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../config/app_config.dart';

class CorreoVisitanteValidator {
  CorreoVisitanteValidator._();

  static const dominiosInstitucionales = {
    'toluca.tecnm.mx',
    'tecnm.mx',
  };

  static const sufijosInstitucionales = [
    'tecnm.mx',
  ];

  static const mensajeFormato = 'Ingrese un correo electrónico válido';

  static const mensajeInstitucional =
      'Use un correo personal del visitante. No se permiten correos institucionales (ej. @toluca.tecnm.mx).';

  static bool esFormatoEmailBasico(String correo) {
    final c = correo.trim();
    return RegExp(r'^[\w.\-+]+@[\w.\-]+\.\w{2,}$').hasMatch(c);
  }

  static String? _dominio(String correo) {
    final c = correo.trim().toLowerCase();
    final partes = c.split('@');
    if (partes.length != 2 || partes.last.isEmpty) return null;
    return partes.last;
  }

  static bool esInstitucional(String correo) {
    final dominio = _dominio(correo);
    if (dominio == null) return false;

    if (dominiosInstitucionales.contains(dominio)) {
      return true;
    }

    for (final sufijo in sufijosInstitucionales) {
      if (dominio == sufijo || dominio.endsWith('.$sufijo')) {
        return true;
      }
    }

    final institucional = AppConfig.dominioInstitucional
        .replaceFirst('@', '')
        .toLowerCase();
    if (institucional.isNotEmpty &&
        (dominio == institucional || dominio.endsWith('.$institucional'))) {
      return true;
    }

    return false;
  }

  static bool esValido(String correo) {
    return esFormatoEmailBasico(correo) && !esInstitucional(correo);
  }

  static String mensajeParaCorreo(String correo) {
    if (!esFormatoEmailBasico(correo)) {
      return mensajeFormato;
    }
    if (esInstitucional(correo)) {
      return mensajeInstitucional;
    }
    return mensajeFormato;
  }

  static String? validarFormulario(String? value) {
    if (value == null || value.trim().isEmpty) {
      return mensajeFormato;
    }
    if (!esFormatoEmailBasico(value)) {
      return mensajeFormato;
    }
    if (esInstitucional(value)) {
      return mensajeInstitucional;
    }
    return null;
  }
}
