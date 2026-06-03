// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_pre_registration_service.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Pre-submit validation and exclusion check.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/validators/visitor_email_validator.dart';
import '../data/visit_request_model.dart';
import 'visitor_enrichment.dart';
import 'visit_request_validator.dart';

/// Pre-submit review result.
class VisitPreRegistrationResult {
  final List<String> nombresExcluidos;

  const VisitPreRegistrationResult({
    this.nombresExcluidos = const [],
  });

  bool get bloqueado => nombresExcluidos.isNotEmpty;
}

class VisitPreRegistrationService {
  VisitPreRegistrationService._();

  /// Validates format, duplicates, and exclusion list (API lookup).
  /// Applies to every visit type (Personal, Proveedor, Institucional, Consulta)
  /// for any authenticated role (solicitante) or vigilante (consulta).
  static Future<VisitPreRegistrationResult> revisarAntesDeEnviar({
    required List<VisitanteModel> visitantes,
    required bool esGrupal,
    bool usarRutaVigilante = false,
  }) async {
    for (final visitante in visitantes) {
      VisitRequestValidator.validarNombre(visitante.nombre);
      _validarCorreoVisitante(visitante.correo);
    }

    if (esGrupal) {
      VisitRequestValidator.validarCorreosDuplicados(
        visitantes.map((v) => v.correo.trim()).toList(),
      );
    }

    final excluidos = await VisitorEnrichmentService.nombresEnExclusion(
      visitantes: visitantes,
      usarRutaVigilante: usarRutaVigilante,
    );

    return VisitPreRegistrationResult(nombresExcluidos: excluidos);
  }

  static void lanzarSiBloqueado(VisitPreRegistrationResult resultado) {
    if (!resultado.bloqueado) return;
    throw ExclusionListException(
      mensaje: AppStrings.mensajeNoPermitidoExclusion(resultado.nombresExcluidos),
    );
  }

  static void _validarCorreoVisitante(String correo) {
    final mensaje = VisitorEmailValidator.validarFormulario(correo);
    if (mensaje != null) {
      throw ValidationException(mensaje: mensaje);
    }
  }
}
