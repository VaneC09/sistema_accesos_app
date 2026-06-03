// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visitor_enrichment.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visitor enrichment and exclusion lookup.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/validators/visitor_email_validator.dart';
import '../data/visitor_lookup_datasource.dart';
import '../data/visitor_lookup_model.dart';
import '../data/visit_request_model.dart';

/// Visitor enrichment result (exclusion detected).
class VisitorEnrichmentResult {
  final List<VisitanteModel> visitantes;
  final List<String> nombresExcluidos;

  const VisitorEnrichmentResult({
    required this.visitantes,
    this.nombresExcluidos = const [],
  });

  /// Whether at least one visitor is on the exclusion list.
  bool get tieneExcluidos => nombresExcluidos.isNotEmpty;
}

/// Looks up email via API and detects exclusion before submit.
class VisitorEnrichmentService {
  final VisitorLookupDatasource _datasource;
  final bool usarRutaVigilante;

  VisitorEnrichmentService({
    VisitorLookupDatasource? datasource,
    this.usarRutaVigilante = false,
  }) : _datasource = datasource ?? VisitorLookupDatasource();

  /// Processes list and returns visitors with detected excluded names.
  Future<VisitorEnrichmentResult> procesar(
    List<VisitanteModel> visitantes,
  ) async {
    final resultado = <VisitanteModel>[];
    final excluidos = <String>[];

    for (final visitante in visitantes) {
      await _evaluarVisitante(visitante, excluidos);
      resultado.add(visitante);
    }

    return VisitorEnrichmentResult(
      visitantes: resultado,
      nombresExcluidos: excluidos,
    );
  }

  Future<void> _evaluarVisitante(
    VisitanteModel visitante,
    List<String> excluidos,
  ) async {
    if (!VisitorEmailValidator.esValido(visitante.correo)) {
      return;
    }

    VisitorLookupModel lookup;
    try {
      lookup = usarRutaVigilante
          ? await _datasource.buscarPorCorreoVigilante(visitante.correo)
          : await _datasource.buscarPorCorreo(visitante.correo);
    } catch (_) {
      throw const ValidationException(
        mensaje: AppStrings.errorValidacionExclusion,
      );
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
    final resultado = await VisitorEnrichmentService(
      usarRutaVigilante: usarRutaVigilante,
    ).procesar(visitantes);
    return resultado.nombresExcluidos;
  }
}

/// Backward-compatible alias — prefer [VisitorEnrichmentService].
@Deprecated('Use VisitorEnrichmentService (MPF-OMEGA-05 §5.5)')
class VisitorEnrichment extends VisitorEnrichmentService {
  VisitorEnrichment({
    super.datasource,
    super.usarRutaVigilante,
  });

  /// Forwards to current service (code that called static method).
  static Future<List<String>> nombresEnExclusion({
    required List<VisitanteModel> visitantes,
    bool usarRutaVigilante = false,
  }) {
    return VisitorEnrichmentService.nombresEnExclusion(
      visitantes: visitantes,
      usarRutaVigilante: usarRutaVigilante,
    );
  }
}
