import '../../../core/validators/correo_visitante_validator.dart';
import '../data/visitante_lookup_datasource.dart';
import '../data/visitante_lookup_model.dart';
import '../data/visit_request_model.dart';

class VisitanteEnriquecimientoResult {
  final List<VisitanteModel> visitantes;
  final List<String> nombresExcluidos;

  const VisitanteEnriquecimientoResult({
    required this.visitantes,
    this.nombresExcluidos = const [],
  });

  bool get tieneExcluidos => nombresExcluidos.isNotEmpty;
}

/// Completa nombre/apellidos desde el API y detecta lista de exclusión.
class VisitanteEnriquecimiento {
  final VisitanteLookupDatasource _datasource;
  final bool usarRutaVigilante;

  VisitanteEnriquecimiento({
    VisitanteLookupDatasource? datasource,
    this.usarRutaVigilante = false,
  }) : _datasource = datasource ?? VisitanteLookupDatasource();

  Future<VisitanteEnriquecimientoResult> procesar(
    List<VisitanteModel> visitantes,
  ) async {
    final resultado = <VisitanteModel>[];
    final excluidos = <String>[];

    for (final v in visitantes) {
      VisitanteLookupModel? lookup;

      if (CorreoVisitanteValidator.esValido(v.correo)) {
        try {
          lookup = usarRutaVigilante
              ? await _datasource.buscarPorCorreoVigilante(v.correo)
              : await _datasource.buscarPorCorreo(v.correo);
        } catch (_) {
          lookup = null;
        }

        if (lookup != null && lookup.enListaExclusion) {
          final etiqueta =
              '${lookup.nombre} ${lookup.apellidos}'.trim().isNotEmpty
                  ? '${lookup.nombre} ${lookup.apellidos}'.trim()
                  : v.correo.trim();
          if (!excluidos.contains(etiqueta)) {
            excluidos.add(etiqueta);
          }
        }
      }

      if (v.nombre.trim().length >= 2 && v.apellidos.trim().length >= 2) {
        resultado.add(v);
        continue;
      }

      if (lookup != null && lookup.existe) {
        resultado.add(VisitanteModel(
          nombre: lookup.nombre,
          apellidos: lookup.apellidos,
          correo: v.correo.trim(),
        ));
      } else {
        resultado.add(v);
      }
    }

    return VisitanteEnriquecimientoResult(
      visitantes: resultado,
      nombresExcluidos: excluidos,
    );
  }

  @Deprecated('Use procesar()')
  Future<List<VisitanteModel>> enriquecer(List<VisitanteModel> visitantes) async {
    final r = await procesar(visitantes);
    return r.visitantes;
  }

  /// Consulta exclusión sin enriquecer (aviso previo al enviar).
  static Future<List<String>> nombresEnExclusion({
    required List<VisitanteModel> visitantes,
    bool usarRutaVigilante = false,
  }) async {
    final r = await VisitanteEnriquecimiento(
      usarRutaVigilante: usarRutaVigilante,
    ).procesar(visitantes);
    return r.nombresExcluidos;
  }
}
