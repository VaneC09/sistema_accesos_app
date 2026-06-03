// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : access_model.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Access scan data models.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/business/flujo_acceso_estados.dart';

class QrScanResultModel {
  final int idQr;
  final String nombreVisitante;
  final String correoVisitante;
  final String motivoVisita;
  final String lugarEncuentro;
  final int toleranciaAntes;
  final int toleranciaDespues;
  final String vigenciaInicio;
  final String vigenciaFin;
  final String accionDisponible;
  /// Action just recorded (entry / exit); from API.
  final String accionRegistrada;
  final String? mensajeRegistro;
  final bool accesoConcedido;
  final String? motivoRechazo;
  final String nombreSolicitante;
  final String departamentoSolicitante;
  final int idEstadoSolicitud;
  final String estadoSolicitud;
  final List<String> estadosAutocompletados;
  final String tipoAcceso;
  final String? eventoTipo;
  final String? eventoResponsable;
  final int? eventoNumeroPersonas;
  final String? eventoLugar;
  final String? eventoFecha;

  const QrScanResultModel({
    required this.idQr,
    required this.nombreVisitante,
    required this.correoVisitante,
    required this.motivoVisita,
    required this.lugarEncuentro,
    required this.toleranciaAntes,
    required this.toleranciaDespues,
    required this.vigenciaInicio,
    required this.vigenciaFin,
    required this.accionDisponible,
    String? accionRegistrada,
    this.mensajeRegistro,
    required this.accesoConcedido,
    required this.nombreSolicitante,
    required this.departamentoSolicitante,
    this.idEstadoSolicitud = 0,
    this.estadoSolicitud = '',
    this.estadosAutocompletados = const [],
    this.motivoRechazo,
    this.tipoAcceso = 'normal',
    this.eventoTipo,
    this.eventoResponsable,
    this.eventoNumeroPersonas,
    this.eventoLugar,
    this.eventoFecha,
  }) : accionRegistrada = accionRegistrada ?? accionDisponible;

  bool get esEvento => tipoAcceso == 'evento';
  bool get esConsulta => tipoAcceso == 'consulta';

  bool get llegaTarde => false;

  bool get tieneEntradaInstitucional =>
      accionDisponible == 'salida' || idEstadoSolicitud >= 5;

  QrScanResultModel copyWith({
    bool? accesoConcedido,
    String? motivoRechazo,
    bool clearMotivoRechazo = false,
    List<String>? estadosAutocompletados,
    int? idEstadoSolicitud,
    String? estadoSolicitud,
    String? accionRegistrada,
    String? mensajeRegistro,
  }) {
    return QrScanResultModel(
      idQr: idQr,
      nombreVisitante: nombreVisitante,
      correoVisitante: correoVisitante,
      motivoVisita: motivoVisita,
      lugarEncuentro: lugarEncuentro,
      toleranciaAntes: toleranciaAntes,
      toleranciaDespues: toleranciaDespues,
      vigenciaInicio: vigenciaInicio,
      vigenciaFin: vigenciaFin,
      accionDisponible: accionDisponible,
      accionRegistrada: accionRegistrada ?? this.accionRegistrada,
      mensajeRegistro: mensajeRegistro ?? this.mensajeRegistro,
      accesoConcedido: accesoConcedido ?? this.accesoConcedido,
      motivoRechazo:
          clearMotivoRechazo ? null : (motivoRechazo ?? this.motivoRechazo),
      nombreSolicitante: nombreSolicitante,
      departamentoSolicitante: departamentoSolicitante,
      idEstadoSolicitud: idEstadoSolicitud ?? this.idEstadoSolicitud,
      estadoSolicitud: estadoSolicitud ?? this.estadoSolicitud,
      estadosAutocompletados:
          estadosAutocompletados ?? this.estadosAutocompletados,
      tipoAcceso: tipoAcceso,
      eventoTipo: eventoTipo,
      eventoResponsable: eventoResponsable,
      eventoNumeroPersonas: eventoNumeroPersonas,
      eventoLugar: eventoLugar,
      eventoFecha: eventoFecha,
    );
  }

  factory QrScanResultModel.fromJson(Map<String, dynamic> json) {
    final visitante   = json['visitante']   as Map<String, dynamic>? ?? {};
    final solicitud   = json['solicitud']   as Map<String, dynamic>? ?? {};
    final solicitante = json['solicitante'] as Map<String, dynamic>? ?? {};
    final evento      = json['evento']        as Map<String, dynamic>? ?? {};
    final tipoAcceso  = json['tipo_acceso']?.toString() ?? 'normal';

    return QrScanResultModel(
      idQr:                   json['id_qr']              as int?    ?? 0,
      nombreVisitante:        '${visitante['nombre'] ?? ''} ${visitante['apellidos'] ?? ''}'.trim(),
      correoVisitante:        visitante['correo_personal']  as String? ?? '',
      motivoVisita:           solicitud['motivo_visita']    as String? ?? '',
      lugarEncuentro:         solicitud['lugar_encuentro']  as String? ??
          evento['lugar']?.toString() ??
          '',
      toleranciaAntes:        (solicitud['tolerancia_antes']   as num?)?.toInt() ?? 0,
      toleranciaDespues:      (solicitud['tolerancia_despues'] as num?)?.toInt() ?? 0,
      vigenciaInicio:         (solicitud['vigencia_inicio'] ?? json['vigencia_inicio'])?.toString() ?? '',
      vigenciaFin:            (solicitud['vigencia_final'] ?? json['vigencia_final'])?.toString() ?? '',
      tipoAcceso:             tipoAcceso,
      eventoTipo:             evento['tipo_evento']?.toString(),
      eventoResponsable:      evento['nombre_responsable']?.toString(),
      eventoNumeroPersonas:   (evento['numero_personas'] as num?)?.toInt(),
      eventoLugar:            evento['lugar']?.toString(),
      eventoFecha:              evento['fecha_evento']?.toString(),
      accionDisponible:       json['accion_disponible']     as String? ?? 'entrada',
      accionRegistrada:       json['accion_registrada']?.toString() ??
          json['accion_disponible']?.toString() ??
          'entrada',
      mensajeRegistro:        json['mensaje_registro']?.toString(),
      accesoConcedido:        json['acceso_concedido']      as bool?   ?? false,
      motivoRechazo:          json['motivo_rechazo']        as String?,
      nombreSolicitante:      solicitante['nombre']         as String? ?? '',
      departamentoSolicitante:solicitante['departamento']   as String? ?? '',
      idEstadoSolicitud:      (json['id_estado_solicitud'] as num?)?.toInt() ?? 0,
      estadoSolicitud:        json['estado_solicitud']      as String? ?? '',
      estadosAutocompletados: (json['estados_autocompletados'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

// 2. MODELO: VISITA DEL DÍA
class VisitaHoyModel {
  final String folio;
  final String nombreVisitante;
  final String motivoVisita;
  final String lugarEncuentro;
  final String departamentoSolicitante;
  final String tipoVisita;
  final DateTime horaVisita;
  final String estado;
  final int idEstadoSolicitud;
  final bool entradaRegistrada;
  final bool salidaRegistrada;

  const VisitaHoyModel({
    required this.folio,
    required this.nombreVisitante,
    required this.motivoVisita,
    required this.lugarEncuentro,
    required this.departamentoSolicitante,
    required this.tipoVisita,
    required this.horaVisita,
    required this.estado,
    this.idEstadoSolicitud = FlujoAccesoEstados.autorizada,
    required this.entradaRegistrada,
    required this.salidaRegistrada,
  });

  String get estadoEtiqueta => FlujoAccesoEstados.etiquetaVisitaHoy(
        idEstadoSolicitud: idEstadoSolicitud,
        estadoNombre: estado,
      );

  factory VisitaHoyModel.fromJson(Map<String, dynamic> json) {
    final visitantes      = json['visitantes'] as List<dynamic>? ?? [];
    final primerVisitante = visitantes.isNotEmpty
        ? visitantes.first as Map<String, dynamic>
        : <String, dynamic>{};

    final nombre = primerVisitante.isNotEmpty
        ? '${primerVisitante['nombre']} ${primerVisitante['apellidos']}'.trim()
        : 'Sin nombre';

    final idEstado = (json['id_estado_solicitud'] as num?)?.toInt() ??
        FlujoAccesoEstados.resolverIdEstado(
          estadoNombre: json['estado_nombre']?.toString() ??
              json['estado']?.toString(),
        ) ??
        FlujoAccesoEstados.autorizada;

    final estadoNombre = (json['estado_nombre'] ?? json['estado'])?.toString() ??
        '';

    final entradaApi = json['entrada_registrada'] as bool?;
    final salidaApi = json['salida_registrada'] as bool?;

    var entradaRegistrada = entradaApi ??
        idEstado >= FlujoAccesoEstados.enInstitucion;

    var salidaRegistrada = salidaApi ??
        idEstado == FlujoAccesoEstados.finalizada;

    var idEstadoMostrar = idEstado;
    var estadoMostrar = estadoNombre;

    if (salidaRegistrada) {
      idEstadoMostrar = FlujoAccesoEstados.finalizada;
      estadoMostrar = FlujoAccesoEstados.nombreFinalizada;
    } else if (entradaRegistrada &&
        idEstadoMostrar < FlujoAccesoEstados.enInstitucion) {
      idEstadoMostrar = FlujoAccesoEstados.enInstitucion;
      estadoMostrar = FlujoAccesoEstados.nombreEnInstitucion;
    }

    final solicitante = json['solicitante'] as Map<String, dynamic>? ?? {};

    return VisitaHoyModel(
      folio:             json['folio']           as String? ?? '',
      nombreVisitante:   nombre,
      motivoVisita:      json['motivo_visita'] as String? ?? '',
      lugarEncuentro:    json['lugar_encuentro'] as String? ?? '',
      departamentoSolicitante:
          solicitante['departamento'] as String? ??
              json['departamento_solicitante'] as String? ??
              '',
      tipoVisita:        json['tipo_visita'] as String? ?? 'Visita',
      horaVisita:        _parseHoraVisita(json),
      estado:            estadoMostrar,
      idEstadoSolicitud: idEstadoMostrar,
      entradaRegistrada: entradaRegistrada,
      salidaRegistrada:  salidaRegistrada,
    );
  }

  static DateTime _parseHoraVisita(Map<String, dynamic> json) {
    final candidatos = [
      json['hora_inicio'],
      json['fecha_inicio'],
      json['hora_visita'],
      json['vigencia_inicio'],
    ];

    for (final valor in candidatos) {
      if (valor == null) continue;
      final fecha = DateTime.tryParse(valor.toString());
      if (fecha != null) return fecha;
    }

    return DateTime.now();
  }
}

// 3. MODELO: REGISTRO MANUAL
class RegistroManualModel {
  final String codigoNumerico;
  final String telefono;
  final String area;

  const RegistroManualModel({
    required this.codigoNumerico,
    required this.telefono,
    required this.area,
  });

  Map<String, dynamic> toJson() => {
    'codigo_numerico': codigoNumerico,
    'telefono':        telefono,
    'area':            area,
  };
}