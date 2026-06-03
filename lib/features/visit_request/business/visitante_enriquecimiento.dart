// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitante_enriquecimiento.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor enrichment and exclusion lookup.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/validators/correo_visitante_validator.dart';
import '../data/visitante_lookup_datasource.dart';
import '../data/visitante_lookup_model.dart';
import '../data/visit_request_model.dart';

/// Visitor enrichment result (exclusion detected).
class VisitanteEnriquecimientoResult {
  final List<VisitanteModel> visitantes;
  final List<String> nombresExcluidos;

  const VisitanteEnriquecimientoResult({
    required this.visitantes,
    this.nombresExcluidos = const [],
  });

  /// Whether at least one visitor is on the exclusion list.
  bool get tieneExcluidos => nombresExcluidos.isNotEmpty;
}

/// Looks up email via API and detects exclusion before submit.
class VisitanteEnriquecimientoService {
  final VisitanteLookupDatasource _datasource;
  final bool usarRutaVigilante;

  VisitanteEnriquecimientoService({
    VisitanteLookupDatasource? datasource,
    this.usarRutaVigilante = false,
  }) : _datasource = datasource ?? VisitanteLookupDatasource();

  /// Processes list and returns visitors with detected excluded names.
  Future<VisitanteEnriquecimientoResult> procesar(
    List<VisitanteModel> visitantes,
  ) async {
    final resultado = <VisitanteModel>[];
    final excluidos = <String>[];

    for (final visitante in visitantes) {
      await _evaluarVisitante(visitante, excluidos);
      resultado.add(visitante);
    }

    return VisitanteEnriquecimientoResult(
      visitantes: resultado,
      nombresExcluidos: excluidos,
    );
  }

  Future<void> _evaluarVisitante(
    VisitanteModel visitante,
    List<String> excluidos,
  ) async {
    if (!CorreoVisitanteValidator.esValido(visitante.correo)) {
      return;
    }

    VisitanteLookupModel lookup;
    try {
      lookup = usarRutaVigilante
          ? await _datasource.buscarPorCorreoVigilante(visitante.correo)
          : await _datasource.buscarPorCorreo(visitante.correo);
    } catch (_) {
      return;
    }

    if (!lookup.enListaExclusion) {
      return;
    }

    final nombreCompleto = '${lookup.nombre} ${lookup.apellidos}'.trim();
    final etiqueta = nombreCompleto.isNotEmpty
        ? nombreCompleto
        : visitante.correo.trim();

    if (!excluidos.contains(etiqueta)) {
      excluidos.add(etiqueta);
    }
  }

  /// Returns only names on exclusion list (static shortcut).
  static Future<List<String>> nombresEnExclusion({
    required List<VisitanteModel> visitantes,
    bool usarRutaVigilante = false,
  }) async {
    final resultado = await VisitanteEnriquecimientoService(
      usarRutaVigilante: usarRutaVigilante,
    ).procesar(visitantes);
    return resultado.nombresExcluidos;
  }
}

/// Backward-compatible alias — prefer [VisitanteEnriquecimientoService].
@Deprecated('Use VisitanteEnriquecimientoService (MPF-OMEGA-05 §5.5)')
class VisitanteEnriquecimiento extends VisitanteEnriquecimientoService {
  VisitanteEnriquecimiento({
    super.datasource,
    super.usarRutaVigilante,
  });

  /// Forwards to current service (code that called static method).
  static Future<List<String>> nombresEnExclusion({
    required List<VisitanteModel> visitantes,
    bool usarRutaVigilante = false,
  }) {
    return VisitanteEnriquecimientoService.nombresEnExclusion(
      visitantes: visitantes,
      usarRutaVigilante: usarRutaVigilante,
    );
  }
}
