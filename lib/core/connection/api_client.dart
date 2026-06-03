// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : api_client.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Central HTTP client with Dio; PATCH support.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../errors/app_exceptions.dart';
import '../errors/app_logger.dart';
import '../utils/api_response_helper.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient _instancia = ApiClient._();
  static ApiClient get instancia => _instancia;

  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _modulo = 'API_CLIENT';

  /// Called when 401 (outside /login) invalidates local session.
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
          AppLogger.infoDetalle(
            _modulo,
            'Petición: ${options.method} ${options.path}',
          );
          return handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.infoDetalle(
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
    final mensajeBackend = ApiResponseHelper.extraerMensajeError(response?.data);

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