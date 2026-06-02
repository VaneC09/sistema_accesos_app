// =============================================================================
// Estados del flujo de acceso en campus (alineado con backend Laravel).
// =============================================================================

import '../errors/app_exceptions.dart';

class FlujoAccesoEstados {
  FlujoAccesoEstados._();

  static const int autorizada = 2;
  static const int enInstitucion = 5;
  static const int enEncuentro = 6;
  static const int enTransitoSalida = 7;
  static const int finalizada = 8;

  static const String nombreEnInstitucion = 'En Institución';
  static const String nombreEnEncuentro = 'En Encuentro';
  static const String nombreEnTransitoSalida = 'En Tránsito a Salida';
  static const String nombreFinalizada = 'Finalizada';
  static const String nombreAutorizada = 'Autorizada';

  /// Etiqueta para la lista "Visitas de hoy" del vigilante.
  static String etiquetaVisitaHoy({
    required int idEstadoSolicitud,
    String? estadoNombre,
  }) {
    switch (idEstadoSolicitud) {
      case enInstitucion:
        return nombreEnInstitucion;
      case enEncuentro:
        return nombreEnEncuentro;
      case enTransitoSalida:
        return nombreEnTransitoSalida;
      case finalizada:
        return nombreFinalizada;
      case autorizada:
        return nombreAutorizada;
      default:
        final nombre = estadoNombre?.trim() ?? '';
        return nombre.isNotEmpty ? nombre : nombreAutorizada;
    }
  }

  static const Set<int> estadosEnCurso = {
    autorizada,
    enInstitucion,
    enEncuentro,
    enTransitoSalida,
  };

  static int? resolverIdEstado({
    int? idEstadoSolicitud,
    String? estadoNombre,
  }) {
    if (idEstadoSolicitud != null && idEstadoSolicitud > 0) {
      return idEstadoSolicitud;
    }
    final nombre = (estadoNombre ?? '').toLowerCase();
    if (nombre.contains('instituci')) return enInstitucion;
    if (nombre.contains('encuentro') && !nombre.contains('tránsito') && !nombre.contains('transito')) {
      return enEncuentro;
    }
    if (nombre.contains('tránsito') || nombre.contains('transito')) {
      return enTransitoSalida;
    }
    if (nombre.contains('finaliz')) return finalizada;
    if (nombre.contains('autoriz')) return autorizada;
    return null;
  }

  /// Llegada al encuentro (solicitante): requiere entrada al campus registrada.
  static void validarLlegadaEncuentro({
    required int? idEstadoSolicitud,
    String? estadoNombre,
    DateTime? horaLlegadaCampus,
  }) {
    if (horaLlegadaCampus == null) {
      throw const ValidationException(
        mensaje:
            'No se puede registrar llegada al encuentro sin que el visitante haya ingresado al campus.',
      );
    }

    final id = resolverIdEstado(
      idEstadoSolicitud: idEstadoSolicitud,
      estadoNombre: estadoNombre,
    );

    final enInstitucion = id == FlujoAccesoEstados.enInstitucion ||
        id == FlujoAccesoEstados.autorizada;

    if (!enInstitucion) {
      throw const ValidationException(
        mensaje:
            'No se puede registrar llegada al encuentro sin que el visitante esté En Institución.',
      );
    }
  }

  /// Salida del encuentro (solicitante): requiere En Encuentro.
  static void validarSalidaEncuentro({
    required int? idEstadoSolicitud,
    String? estadoNombre,
    DateTime? horaLlegadaArea,
  }) {
    final id = resolverIdEstado(
      idEstadoSolicitud: idEstadoSolicitud,
      estadoNombre: estadoNombre,
    );

    if (id != enEncuentro) {
      throw const ValidationException(
        mensaje:
            'No se puede registrar salida del encuentro sin que el visitante esté En Encuentro.',
      );
    }
  }

  /// Escaneo de salida (vigilante): normalmente En Tránsito a Salida.
  static bool puedeEscanearSalidaDirecta({
    required int? idEstadoSolicitud,
    String? estadoNombre,
  }) {
    final id = resolverIdEstado(
      idEstadoSolicitud: idEstadoSolicitud,
      estadoNombre: estadoNombre,
    );
    return id == enTransitoSalida;
  }

  /// Excepción: entrada institucional sin pasos intermedios.
  static bool aplicaAutocompletadoEnSalida({
    required int? idEstadoSolicitud,
    String? estadoNombre,
    required bool tieneEntradaInstitucion,
  }) {
    if (!tieneEntradaInstitucion) return false;
    final id = resolverIdEstado(
      idEstadoSolicitud: idEstadoSolicitud,
      estadoNombre: estadoNombre,
    );
    return id == enInstitucion || id == enEncuentro;
  }

  static String mensajeAutocompletado(List<String> estados) {
    if (estados.isEmpty) return '';
    final partes = <String>[];
    for (final e in estados) {
      if (e == 'en_encuentro') {
        partes.add('En Encuentro');
      } else if (e == 'en_transito_salida') {
        partes.add('En Tránsito a Salida');
      }
    }
    if (partes.isEmpty) return '';
    return 'Se registraron automáticamente: ${partes.join(' y ')}.';
  }
}
