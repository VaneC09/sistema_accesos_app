// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : buildings_catalog.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Building catalog for meeting locations.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class BuildingsCatalog {
  BuildingsCatalog._();

  /// Exact values for API `lugar_encuentro`.
  static const List<String> valores = [
    'Edificio A — Edificio Administrativo',
    'Edificio B — Centro de Información',
    'Edificio B-1 — Centro de Cómputo',
    'Edificio B-2 — Ingeniería Industrial',
    'Edificio B-3 — Posgrados e Investigación',
    'Edificio B-4 — Ingeniería Logística y Subdirección Académica',
    'Edificio B-5 — Laboratorio de Ingeniería Ambiental',
    'Edificio C-1 — Unidad de Apoyo Tutorial',
    'Edificio C-2 — Desarrollo Académico',
    'Edificio C-3 — Lenguas Extranjeras y Sala de Titulación',
    'Edificio D — Cubículos de Ingeniería Química',
    'Edificio D-1 — Laboratorio de Ingeniería Electrónica',
    'Edificio D-3 — Ingeniería Mecatrónica',
    'Edificio F',
    'Edificio G — Sindicato',
    'Edificio G — Laboratorio de Análisis',
    'Edificio H — Cafetería',
    'Edificio I — Ciencias Básicas',
    'Edificio J — Laboratorio de Química',
    'Edificio K — Gestión Tecnológica y Vinculación',
    'Edificio K — Sala Audiovisual y Laboratorio',
    'Edificio M — Ingeniería Electromecánica',
    'Edificio N — Laboratorio de Análisis',
    'Edificio O — Actividades Extraescolares',
    'Edificio P — Ingeniería Química',
    'Edificio Q — Ingeniería Electrónica',
    'Edificio R — Almacén General y Departamento de Mantenimiento',
    'Edificio S — LIEM',
    'Edificio T — Ingeniería TICs y Sistemas',
    'Edificio U — Cubículos de Profesores',
    'Edificio X — Servicios Escolares',
    'Edificio Y — Ingeniería en GE',
    'Edificio Z — Ingeniería en GE',
  ];

  /// Visible label in lists and dropdown (without building prefix).
  static String etiquetaUi(String valorBackend) {
    return valorBackend
        .replaceAll(RegExp(r'Edificio\s+', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<String> filtrar(String consulta) {
    final q = consulta.trim().toLowerCase();
    if (q.isEmpty) return List<String>.from(valores);

    return valores.where((valor) {
      final ui = etiquetaUi(valor).toLowerCase();
      return ui.contains(q) || valor.toLowerCase().contains(q);
    }).toList();
  }

  static bool esValorValido(String? valor) {
    if (valor == null || valor.trim().isEmpty) return false;
    return valores.contains(valor.trim());
  }

  /// Allowed locations for walk-in consultation visits (RF-014).
  static const List<String> valoresConsulta = [
    'Edificio B — Centro de Información',
    'Edificio C-2 — Desarrollo Académico',
  ];

  static bool esLugarConsultaValido(String? valor) {
    if (valor == null || valor.trim().isEmpty) return false;
    return valoresConsulta.contains(valor.trim());
  }

  static List<String> filtrarConsulta(String consulta) {
    final q = consulta.trim().toLowerCase();
    if (q.isEmpty) return List<String>.from(valoresConsulta);

    return valoresConsulta.where((valor) {
      final ui = etiquetaUi(valor).toLowerCase();
      return ui.contains(q) || valor.toLowerCase().contains(q);
    }).toList();
  }
}
