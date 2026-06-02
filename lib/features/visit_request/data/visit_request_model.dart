import '../../../core/utils/api_response_helper.dart';

/// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : visit_request_model.dart
// Módulo    : features/visit_request/data
// Autor     : Omega Company
// Fecha     : 2026-05-25
// Versión   : 1.0.1
// Cambio    : Corrige mapeo de tipo de visita.
//              Consulta NO pertenece a solicitud normal.
// =============================================================================

class VisitanteModel {
  final String nombre;
  final String apellidos;
  final String correo;

  const VisitanteModel({
    required this.nombre,
    this.apellidos = '',
    required this.correo,
  });

  factory VisitanteModel.fromJson(Map<String, dynamic> json) {
    return VisitanteModel(
      nombre: json['nombre']?.toString() ?? '',
      apellidos: json['apellidos']?.toString() ?? '',
      correo: json['correo']?.toString() ??
          json['correo_personal']?.toString() ??
          json['email']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellidos': apellidos,
      'correo': correo,
    };
  }
}

class VisitRequestModel {
  final int? idSolicitud;
  final String tipoVisita;
  final bool esGrupal;
  final List<VisitanteModel> visitantes;
  final String lugarDestino;
  final DateTime fechaVisita;
  final String motivoVisita;
  final int toleranciaAntesMinutos;
  final int toleranciaDespuesMinutos;
  final String estado;
  final int idEstadoSolicitud;
  final String? folio;
  final DateTime? fechaCreacion;
  final int? idSolicitante;
  final int reenviosQr;
  final DateTime? horaLlegadaArea;
  final DateTime? horaSalidaArea;
  final DateTime? horaLlegadaCampus;
  final bool? puedeConfirmarLlegada;
  final bool? puedeConfirmarSalida;
  final bool? puedeCancelar;
  final String? mensajeCancelacionNoDisponible;
  final bool? visitaNoRealizada;
  final String? mensajeVisitaNoRealizada;
  final bool? puedeEliminar;
  final bool? fechaVisitaPasada;
  final String? accionGestion;

  const VisitRequestModel({
    this.idSolicitud,
    required this.tipoVisita,
    required this.esGrupal,
    required this.visitantes,
    required this.lugarDestino,
    required this.fechaVisita,
    required this.motivoVisita,
    required this.toleranciaAntesMinutos,
    required this.toleranciaDespuesMinutos,
    this.estado = 'Pendiente',
    this.idEstadoSolicitud = 1,
    this.folio,
    this.fechaCreacion,
    this.idSolicitante,
    this.reenviosQr = 0,
    this.horaLlegadaArea,
    this.horaSalidaArea,
    this.horaLlegadaCampus,
    this.puedeConfirmarLlegada,
    this.puedeConfirmarSalida,
    this.puedeCancelar,
    this.mensajeCancelacionNoDisponible,
    this.visitaNoRealizada,
    this.mensajeVisitaNoRealizada,
    this.puedeEliminar,
    this.fechaVisitaPasada,
    this.accionGestion,
  });

  factory VisitRequestModel.fromJson(Map<String, dynamic> json) {
    final numeroVisitantes = _toInt(
      json['numero_visitantes'],
      defaultValue: 1,
    );

    final estadoId = _toInt(
      json['id_estado_solicitud'],
      defaultValue: 1,
    );

    final idTipoSolicitud = _toInt(
      json['id_tipo_solicitud'],
      defaultValue: 3,
    );

    String tipo = json['tipo_visita']?.toString() ?? '';

    // En backend, json['tipo'] puede venir como Individual / Grupal.
    // Eso NO es el tipo real de visita para móvil.
    // Por eso se usa id_tipo_solicitud.
    if (tipo.isEmpty ||
        tipo.toLowerCase().trim() == 'individual' ||
        tipo.toLowerCase().trim() == 'grupal') {
      tipo = _mapearTipoSolicitud(idTipoSolicitud);
    }

    return VisitRequestModel(
      idSolicitud: _toNullableInt(json['id_solicitud']),
      tipoVisita: tipo,
      esGrupal: numeroVisitantes > 1,
      visitantes: ApiResponseHelper.parseMapList(json['visitantes'])
          .map(VisitanteModel.fromJson)
          .toList(),
      lugarDestino: json['lugar_encuentro']?.toString() ?? '',
      fechaVisita: DateTime.tryParse(
        json['fecha_inicio']?.toString() ?? '',
      ) ??
          DateTime.now(),
      motivoVisita: json['motivo_visita']?.toString() ?? '',
      toleranciaAntesMinutos: _toInt(
        json['tolerancia_antes'],
        defaultValue: 15,
      ),
      toleranciaDespuesMinutos: _toInt(
        json['tolerancia_despues'],
        defaultValue: 15,
      ),
      estado: _obtenerEstado(json, estadoId),
      idEstadoSolicitud: estadoId,
      folio: json['folio']?.toString() ??
          'VIS-${json['id_solicitud']?.toString().padLeft(8, '0') ?? '00000000'}',
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.tryParse(json['fecha_creacion'].toString())
          : null,
      idSolicitante: _toNullableInt(json['id_solicitante']),
      reenviosQr: _toInt(
        json['reenvios'] ?? json['reenvios_qr'] ?? json['envios_qr'],
      ),
      horaLlegadaArea: _parseFecha(
        json['hora_llegada_area']
            ?? json['hora_llegada_encuentro']
            ?? _visitaCampo(json, 'hora_llegada_area'),
      ),
      horaSalidaArea: _parseFecha(
        json['hora_salida_area']
            ?? json['hora_salida_encuentro']
            ?? _visitaCampo(json, 'hora_salida_area'),
      ),
      horaLlegadaCampus: _parseFecha(
        json['hora_llegada_campus'] ?? _visitaCampo(json, 'hora_llegada_campus'),
      ),
      puedeConfirmarLlegada: _parseBool(json['puede_confirmar_llegada']),
      puedeConfirmarSalida: _parseBool(json['puede_confirmar_salida']),
      puedeCancelar: _parseBool(json['puede_cancelar']),
      mensajeCancelacionNoDisponible:
          json['mensaje_cancelacion_no_disponible']?.toString(),
      visitaNoRealizada: _parseBool(json['visita_no_realizada']),
      mensajeVisitaNoRealizada:
          json['mensaje_visita_no_realizada']?.toString(),
      puedeEliminar: _parseBool(json['puede_eliminar']),
      fechaVisitaPasada: _parseBool(json['fecha_visita_pasada']),
      accionGestion: json['accion_gestion']?.toString(),
    );
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value == 1 || value == '1' || value == 'true') return true;
    if (value == 0 || value == '0' || value == 'false') return false;
    return null;
  }

  static dynamic _visitaCampo(Map<String, dynamic> json, String campo) {
    final visita = json['visita'];
    if (visita is Map<String, dynamic>) return visita[campo];
    return null;
  }

  static DateTime? _parseFecha(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static String _obtenerEstado(Map<String, dynamic> json, int estadoId) {
    String? nombre = json['estado_nombre']?.toString().trim();
    if (nombre == null || nombre.isEmpty) {
      final estadoObj = json['estado'];
      if (estadoObj is Map<String, dynamic>) {
        nombre = estadoObj['nombre']?.toString().trim();
      } else {
        nombre = estadoObj?.toString().trim();
      }
    }

    if (nombre != null && nombre.isNotEmpty) {
      return _normalizarEstado(nombre);
    }
    return _mapearEstado(estadoId);
  }

  static String _normalizarEstado(String estado) {
    final lower = estado.toLowerCase().trim();
    if (lower == 'pendiente') return 'Pendiente';
    if (lower == 'autorizada' || lower == 'aprobada') return 'Autorizada';
    if (lower.contains('instituci') && !lower.contains('finaliz')) {
      return 'En Institución';
    }
    if (lower.contains('encuentro') &&
        !lower.contains('tránsito') &&
        !lower.contains('transito')) {
      return 'En Encuentro';
    }
    if (lower.contains('tránsito') || lower.contains('transito')) {
      return 'En Tránsito a Salida';
    }
    if (lower.contains('finaliz')) return 'Finalizada';
    if (lower.contains('rechaz')) return 'Rechazada';
    if (lower.contains('cancel')) return 'Cancelada';
    return estado;
  }

  static String _mapearEstado(int id) {
    switch (id) {
      case 1:
        return 'Pendiente';
      case 2:
        return 'Autorizada';
      case 3:
        return 'Rechazada';
      case 4:
        return 'Cancelada';
      case 5:
        return 'En Institución';
      case 6:
        return 'En Encuentro';
      case 7:
        return 'En Tránsito a Salida';
      case 8:
        return 'Finalizada';
      default:
        return 'Pendiente';
    }
  }

  static String _mapearTipoSolicitud(int id) {
    switch (id) {
      case 1:
        return 'Proveedor';
      case 2:
        return 'Institucional / Negocios';
      case 3:
        return 'Personal';
      default:
        return 'Personal';
    }
  }

  static int _obtenerIdTipoSolicitud(String tipo) {
    final tipoNormalizado = tipo.toLowerCase().trim();

    if (tipoNormalizado.contains('proveedor')) {
      return 1;
    }

    if (tipoNormalizado.contains('institucional') ||
        tipoNormalizado.contains('negocios')) {
      return 2;
    }

    if (tipoNormalizado.contains('personal')) {
      return 3;
    }

    return 3;
  }

  static int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? defaultValue;
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo_visita': tipoVisita,
      'fecha_inicio': fechaVisita.toIso8601String(),
      'lugar_encuentro': lugarDestino,
      'motivo_visita': motivoVisita,
      'id_tipo_solicitud': _obtenerIdTipoSolicitud(tipoVisita),
      'tolerancia_antes': toleranciaAntesMinutos,
      'tolerancia_despues': toleranciaDespuesMinutos,
      'numero_visitantes': visitantes.length,
      'visitantes': visitantes.map((v) => v.toJson()).toList(),
    };
  }
}

class CatalogoModel {
  final int id;
  final String nombre;

  const CatalogoModel({
    required this.id,
    required this.nombre,
  });

  factory CatalogoModel.fromJson(Map<String, dynamic> json) {
    return CatalogoModel(
      id: json['id'] as int? ??
          json['id_tipo_solicitud'] as int? ??
          0,
      nombre: json['nombre']?.toString() ?? '',
    );
  }
}