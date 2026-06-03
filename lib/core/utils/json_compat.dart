// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : json_compat.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Tolerant JSON parsing for Laravel compatibility.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

/// Tolerant JSON parsing for Laravel response compatibility.
class JsonCompat {
  JsonCompat._();

  /// Reads the first non-empty field among [claves] in [json].
  static String leerString(
    Map<String, dynamic> json,
    List<String> claves, {
    String porDefecto = '',
  }) {
    for (final clave in claves) {
      final valor = json[clave];
      if (valor == null) {
        continue;
      }
      final texto = valor.toString().trim();
      if (texto.isNotEmpty) {
        return texto;
      }
    }
    return porDefecto;
  }

  /// Parses [valor] to int with [porDefecto] if not parseable.
  static int leerInt(
    dynamic valor, {
    int porDefecto = 0,
  }) {
    if (valor == null) {
      return porDefecto;
    }
    if (valor is int) {
      return valor;
    }
    if (valor is double) {
      return valor.round();
    }
    return int.tryParse(valor.toString()) ?? porDefecto;
  }

  /// Parses [valor] to nullable int.
  static int? leerIntNullable(dynamic valor) {
    if (valor == null) {
      return null;
    }
    if (valor is int) {
      return valor;
    }
    if (valor is double) {
      return valor.round();
    }
    return int.tryParse(valor.toString());
  }

  /// Parses [valor] to bool (0/1, true/false, yes/no).
  static bool leerBool(
    dynamic valor, {
    bool porDefecto = false,
  }) {
    if (valor == null) {
      return porDefecto;
    }
    if (valor is bool) {
      return valor;
    }
    if (valor is int) {
      return valor != 0;
    }
    final t = valor.toString().toLowerCase().trim();
    if (t == 'true' || t == '1' || t == 'si' || t == 'sí') {
      return true;
    }
    if (t == 'false' || t == '0' || t == 'no') {
      return false;
    }
    return porDefecto;
  }

  /// Parses [valor] to nullable bool.
  static bool? leerBoolNullable(dynamic valor) {
    if (valor == null) {
      return null;
    }
    if (valor is bool) {
      return valor;
    }
    if (valor is int) {
      return valor != 0;
    }
    final t = valor.toString().toLowerCase().trim();
    if (t == 'true' || t == '1' || t == 'si' || t == 'sí') {
      return true;
    }
    if (t == 'false' || t == '0' || t == 'no') {
      return false;
    }
    return null;
  }

  /// Parses ISO date from [valor].
  static DateTime? leerFecha(dynamic valor) {
    if (valor == null) {
      return null;
    }
    return DateTime.tryParse(valor.toString());
  }
}
