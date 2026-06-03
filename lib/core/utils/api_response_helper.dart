// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : api_response_helper.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Laravel API response parsing helpers.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

class PaginacionLaravel {

  final int paginaActual;

  final int ultimaPagina;

  final int total;

  final bool hayMasPaginas;



  const PaginacionLaravel({

    required this.paginaActual,

    required this.ultimaPagina,

    required this.total,

    required this.hayMasPaginas,

  });



  static const vacia = PaginacionLaravel(

    paginaActual: 1,

    ultimaPagina: 1,

    total: 0,

    hayMasPaginas: false,

  );

}



class ApiResponseHelper {

  ApiResponseHelper._();



  static List<dynamic> extraerLista(dynamic body) {

    if (body == null) return [];

    if (body is List) return body;



    if (body is Map) {

      final map = Map<String, dynamic>.from(body);



      if (map.containsKey('data')) {

        return _listaDesdeValor(map['data']);

      }



      if (_esListaIndexada(map)) {

        return _mapaIndexadoALista(map);

      }



      if (_pareceRegistro(map)) {

        return [map];

      }

    }



    return [];

  }



  /// Requests/authorizations: `{ message, data: { data: [...], current_page } }`.

  static List<Map<String, dynamic>> parsePaginatedItems(dynamic body) {

    if (body == null) return [];



    dynamic raiz = body;

    if (body is Map) {

      final map = Map<String, dynamic>.from(body);

      if (map.containsKey('data')) {

        raiz = map['data'];

      }

    }



    if (raiz is List) {

      return raiz

          .whereType<Map>()

          .map((e) => Map<String, dynamic>.from(e))

          .toList();

    }



    if (raiz is Map) {

      final paginado = Map<String, dynamic>.from(raiz);

      final items = paginado['data'];

      if (items is List) {

        return items

            .whereType<Map>()

            .map((e) => Map<String, dynamic>.from(e))

            .toList();

      }

      if (_esListaIndexada(paginado)) {

        return _mapaIndexadoALista(paginado)

            .whereType<Map>()

            .map((e) => Map<String, dynamic>.from(e))

            .toList();

      }

    }



    return [];

  }



  static List<Map<String, dynamic>> parseMapList(dynamic value) {

    final paginada = parsePaginatedItems(value);

    if (paginada.isNotEmpty) return paginada;



    final raw = extraerLista(value);

    if (raw.isEmpty && value is Map) {

      return extraerLista({'data': value})

          .whereType<Map>()

          .map((e) => Map<String, dynamic>.from(e))

          .toList();

    }



    return raw

        .whereType<Map>()

        .map((e) => Map<String, dynamic>.from(e))

        .toList();

  }



  static PaginacionLaravel extraerPaginacion(dynamic body) {

    if (body is! Map) return PaginacionLaravel.vacia;



    final map = Map<String, dynamic>.from(body);

    final paginador = map['data'];



    if (paginador is! Map) {

      return PaginacionLaravel.vacia;

    }



    final paginadorMap = Map<String, dynamic>.from(paginador);

    if (!_esPaginadorLaravel(paginadorMap)) {

      return PaginacionLaravel.vacia;

    }



    final meta = paginadorMap;

    final actual = _toInt(meta['current_page'], defaultValue: 1);

    final ultima = _toInt(meta['last_page'], defaultValue: 1);

    final total = _toInt(meta['total']);



    return PaginacionLaravel(

      paginaActual: actual,

      ultimaPagina: ultima,

      total: total,

      hayMasPaginas: actual < ultima,

    );

  }



  static Map<String, dynamic> extraerMapa(dynamic body) {

    if (body is Map<String, dynamic>) {

      final data = body['data'];

      if (data is Map<String, dynamic>) return data;

      return body;

    }

    return {};

  }



  static String extraerMensaje(
    dynamic body, {
    String fallback = '',
  }) {
    return extraerMensajeError(body) ?? fallback;
  }

  /// Readable message from Laravel responses (`message` + `errors`).
  static String? extraerMensajeError(dynamic body) {
    if (body is! Map) return null;

    final map = Map<String, dynamic>.from(body);
    final errores = map['errors'];

    if (errores is Map) {
      for (final valor in errores.values) {
        if (valor is List && valor.isNotEmpty) {
          final texto = valor.first?.toString().trim() ?? '';
          if (texto.isNotEmpty) return texto;
        }
        if (valor is String && valor.trim().isNotEmpty) {
          return valor.trim();
        }
      }
    }

    final mensaje = map['message']?.toString().trim();
    if (mensaje != null && mensaje.isNotEmpty) {
      return mensaje;
    }

    return null;
  }



  static List<dynamic> _listaDesdeValor(dynamic data) {

    if (data == null) return [];

    if (data is List) return data;



    if (data is Map) {

      final map = Map<String, dynamic>.from(data);



      if (_esPaginadorLaravel(map) && map['data'] is List) {

        return map['data'] as List;

      }



      if (map['data'] is List) {

        return map['data'] as List;

      }



      if (_esListaIndexada(map)) {

        return _mapaIndexadoALista(map);

      }



      if (_pareceRegistro(map)) {

        return [map];

      }

    }



    return [];

  }



  static bool _esPaginadorLaravel(Map<String, dynamic> map) {

    return map.containsKey('current_page') &&

        map.containsKey('data') &&

        map['data'] is List;

  }



  static bool _pareceRegistro(Map<String, dynamic> map) {

    if (_esPaginadorLaravel(map)) return false;

    if (map.containsKey('current_page') || map.containsKey('last_page')) {

      return false;

    }



    const claves = [

      'id_notificaciones',

      'id_qr',

      'codigo_numerico',

      'codigo_qr',

      'id_solicitud',

      'folio',

      'mensaje',

      'leida',

      'fecha_creado',

    ];

    return claves.any(map.containsKey);

  }



  static bool _esListaIndexada(Map<String, dynamic> map) {

    if (map.isEmpty) return false;

    return map.keys.every((k) => int.tryParse(k) != null);

  }



  static List<dynamic> _mapaIndexadoALista(Map<String, dynamic> map) {

    final indices = map.keys.map(int.parse).toList()..sort();

    return indices.map((i) => map[i.toString()]).toList();

  }



  static int _toInt(dynamic value, {int defaultValue = 0}) {

    if (value == null) return defaultValue;

    if (value is int) return value;

    return int.tryParse(value.toString()) ?? defaultValue;

  }

}


