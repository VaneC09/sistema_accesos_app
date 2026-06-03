// =============================================================================
// Proyecto  : Sistema de Gestión de Accesos y Visitas
// Archivo   : api_client.dart
// Módulo    : core/connection
// Autor     : Omega Company
// Fecha     : 2026-05-29
// Versión   : 1.0.2
// Descripción: Cliente HTTP centralizado con Dio — Incluye soporte PATCH
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../errors/app_exceptions.dart';
import '../errors/app_logger.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient _instancia = ApiClient._();
  static ApiClient get instancia => _instancia;

  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _modulo = 'API_CLIENT';

  /// Se invoca cuando un 401 (fuera de /login) invalida la sesión local.
  void Function()? onSesionExpirada;

  bool _notificandoSesionExpirada = false;

  void inicializar() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: Duration(seconds: AppConfig.timeoutConexionSegundos),
        receiveTimeout: Duration(seconds: AppConfig.timeoutRespuestaSegundos),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );

    _agregarInterceptores();
    AppLogger.info(_modulo, 'Cliente HTTP inicializado — ${AppConfig.baseUrl}');
  }

  void _agregarInterceptores() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: AppConfig.claveToken);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          AppLogger.info(_modulo, 'Petición: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.info(
            _modulo,
            'Respuesta: ${response.statusCode} ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
        onError: (error, handler) async {
          AppLogger.error(
            _modulo,
            'Error: ${error.response?.statusCode} ${error.requestOptions.path}',
          );

          if (error.response?.statusCode == 401) {
            final path = error.requestOptions.path;
            final ignorar = path.contains('/login')
                || path.contains('/logout')
                || path.contains('/notificaciones');
            if (!ignorar && !_notificandoSesionExpirada) {
              _notificandoSesionExpirada = true;
              AppLogger.warning(_modulo, 'Token expirado — cerrando sesión');
              await _limpiarSesion();
              onSesionExpirada?.call();
              _notificandoSesionExpirada = false;
            }
          }

          return handler.next(error);
        },
      ),
    );
  }

  Future<Response> get(String endpoint, {Map<String, dynamic>? parametros}) async {
    try {
      final respuesta = await _dio.get(endpoint, queryParameters: parametros);
      return respuesta;
    } catch (e) {
      throw _manejarError(e);
    }
  }

  Future<Response> post(String endpoint, {Map<String, dynamic>? datos}) async {
    try {
      final respuesta = await _dio.post(endpoint, data: datos);
      return respuesta;
    } catch (e) {
      throw _manejarError(e);
    }
  }

  Future<Response> put(String endpoint, {Map<String, dynamic>? datos}) async {
    try {
      final respuesta = await _dio.put(endpoint, data: datos);
      return respuesta;
    } catch (e) {
      throw _manejarError(e);
    }
  }

  Future<Response> delete(String endpoint) async {
    try {
      final respuesta = await _dio.delete(endpoint);
      return respuesta;
    } catch (e) {
      throw _manejarError(e);
    }
  }

  // ── NUEVO MÉTODO ADAPTADO ──────────────────────────────────────────────────
  Future<Response> patch(String endpoint, {Map<String, dynamic>? datos}) async {
    try {
      final respuesta = await _dio.patch(endpoint, data: datos);
      return respuesta;
    } catch (e) {
      throw _manejarError(e);
    }
  }

  AppException _manejarError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          AppLogger.error(_modulo, 'Timeout de conexión');
          return const TimeoutException(
            mensaje: 'Tiempo de espera agotado. Intente nuevamente',
          );
        case DioExceptionType.connectionError:
          AppLogger.error(_modulo, 'Sin conexión a internet');
          return const NetworkException(
            mensaje: 'Sin conexión. Verifique su red e intente nuevamente',
          );
        case DioExceptionType.badResponse:
          return _manejarCodigoHttp(
            error.response?.statusCode,
            error.response,
          );
        default:
          AppLogger.error(_modulo, 'Error desconocido: ${error.message}');
          return const NetworkException(
            mensaje: 'Error de conexión. Intente nuevamente',
          );
      }
    }

    AppLogger.critical(_modulo, 'Error no controlado: $error');
    return const ServerException(
      mensaje: 'Error inesperado. Contacte al administrador',
    );
  }

  AppException _manejarCodigoHttp(int? codigo, [Response? response]) {
    final mensajeBackend = _extraerMensajeError(response?.data);

    switch (codigo) {
      case 400:
        return ValidationException(
          mensaje: mensajeBackend ?? 'Datos incorrectos. Verifique la información',
        );
      case 401:
        return UnauthorizedException(
          mensaje: mensajeBackend ?? 'Credenciales inválidas. Intente nuevamente',
        );
      case 403:
        return ForbiddenException(
          mensaje: mensajeBackend ?? 'No tiene permisos para realizar esta acción',
        );
      case 404:
        return NotFoundException(
          mensaje: mensajeBackend ??
              'Ruta no encontrada. Verifique que el API tenga POST /api/vigilante/consulta',
        );
      case 204:
        return ServerException(
          mensaje: mensajeBackend ??
              'El servidor respondió sin contenido (204). Actualice Laravel y reinicie el API.',
        );
      case 422:
        return ValidationException(
          mensaje: mensajeBackend ?? 'Datos incorrectos. Verifique la información',
        );
      default:
        AppLogger.error(_modulo, 'Error servidor: $codigo');
        return ServerException(
          mensaje: mensajeBackend ?? 'Error del servidor. Intente más tarde',
        );
    }
  }

  /// Mensaje legible desde respuestas Laravel (`message` + `errors`).
  static String? _extraerMensajeError(dynamic body) {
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

  Future<void> _limpiarSesion() async {
    await _storage.delete(key: AppConfig.claveToken);
    await _storage.delete(key: AppConfig.claveUsuario);
    await _storage.delete(key: AppConfig.claveRol);
    await _storage.delete(key: AppConfig.claveTelefonoVigilante);
    await _storage.delete(key: AppConfig.claveAreaVigilante);
    await _storage.delete(key: AppConfig.claveInicioJornada);
    await _storage.delete(key: AppConfig.claveUltimaActividadVigilante);
    AppLogger.info(_modulo, 'Sesión eliminada del almacenamiento seguro');
  }

  Future<void> cerrarSesion() async {
    await _limpiarSesion();
  }
}