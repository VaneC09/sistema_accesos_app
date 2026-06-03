// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : solicitud_pre_registro_service.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Pre-submit validation and exclusion check.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/validators/correo_visitante_validator.dart';
import '../data/visit_request_model.dart';
import 'visitante_enriquecimiento.dart';
import 'visit_request_validator.dart';

/// Pre-submit review result.
class SolicitudPreRegistroResultado {
  final List<String> nombresExcluidos;

  const SolicitudPreRegistroResultado({
    this.nombresExcluidos = const [],
  });

  bool get bloqueado => nombresExcluidos.isNotEmpty;
}

class SolicitudPreRegistroService {
  SolicitudPreRegistroService._();

  /// Validates format, duplicates, and exclusion list (API lookup).
  static Future<SolicitudPreRegistroResultado> revisarAntesDeEnviar({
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

    final excluidos = await VisitanteEnriquecimientoService.nombresEnExclusion(
      visitantes: visitantes,
      usarRutaVigilante: usarRutaVigilante,
    );

    return SolicitudPreRegistroResultado(nombresExcluidos: excluidos);
  }

  static void lanzarSiBloqueado(SolicitudPreRegistroResultado resultado) {
    if (!resultado.bloqueado) return;
    throw ValidationException(
      mensaje: AppStrings.mensajeNoPermitidoExclusion(resultado.nombresExcluidos),
    );
  }

  static void _validarCorreoVisitante(String correo) {
    final mensaje = CorreoVisitanteValidator.validarFormulario(correo);
    if (mensaje != null) {
      throw ValidationException(mensaje: mensaje);
    }
  }
}
