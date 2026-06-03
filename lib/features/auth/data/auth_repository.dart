// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : auth_repository.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Auth repository (RF-009–RF-012).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/app_logger.dart';
import 'auth_datasource.dart';
import 'auth_model.dart';

class AuthRepository {
  final AuthDatasource _datasource;
  final FlutterSecureStorage _storage;
  static const String _modulo = 'AUTH_REPOSITORY';

  AuthRepository({
    AuthDatasource? datasource,
    FlutterSecureStorage? storage,
  })  : _datasource = datasource ?? AuthDatasource(),
        _storage = storage ?? const FlutterSecureStorage();

  // Login empleado — SIN CAMBIOS
  Future<AuthModel> login(String usuario, String contrasena) async {
    try {
      final modelo = await _datasource.login(usuario, contrasena);
      await _guardarSesion(modelo);
      return modelo;
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error en login: $e');
      throw const ServerException(
          mensaje: 'Error inesperado. Contacte al administrador');
    }
  }

  // Login vigilante — guarda teléfono y área localmente, NO llama logout en backend
  Future<AuthModel> loginVigilante(String telefono, String area) async {
    try {
      final modelo = await _datasource.loginVigilante(telefono, area);
      await _guardarSesion(modelo);
      // Guardar teléfono y área por separado para incluirlos en peticiones
      await _storage.write(key: AppConfig.claveTelefonoVigilante, value: telefono);
      await _storage.write(key: AppConfig.claveAreaVigilante,     value: area);
      return modelo;
    } on AppException {
      rethrow;
    } catch (e) {
      AppLogger.error(_modulo, 'Error en login vigilante: $e');
      throw const ServerException(
          mensaje: 'No fue posible registrar el acceso. Intente nuevamente');
    }
  }

  /// Clears local storage only (e.g. after 401 already cleared by ApiClient).
  Future<void> limpiarSesionLocal() async {
    await _limpiarSesion();
  }

  Future<void> logout() async {
    try {
      final rol = await _storage.read(key: AppConfig.claveRol);
      // Solo el empleado tiene sesión Sanctum — el vigilante no
      if (rol != 'vigilante') {
        await _datasource.logout('');
      }
    } catch (e) {
      AppLogger.warning(_modulo, 'Error al cerrar sesión en backend: $e');
    } finally {
      await _limpiarSesion();
    }
  }

  // ¡FIX IMPLEMENTADO DE FORMA CORRECTA! 👍
  Future<AuthModel?> obtenerSesionActiva() async {
    try {
      final usuarioJson = await _storage.read(key: AppConfig.claveUsuario);
      if (usuarioJson == null) return null;

      final modelo = AuthModel.fromString(usuarioJson);

      // Para empleados adicionalmente verificamos que el token exista
      if (modelo.rol != 'vigilante' && !modelo.tieneTokenSanctum) return null;

      return modelo;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al obtener sesión activa: $e');
      return null;
    }
  }

  Future<void> _guardarSesion(AuthModel modelo) async {
    await _storage.write(key: AppConfig.claveToken,   value: modelo.token);
    await _storage.write(key: AppConfig.claveUsuario, value: modelo.toString());
    await _storage.write(key: AppConfig.claveRol,     value: modelo.rol);
    AppLogger.info(_modulo, 'Sesión guardada — rol: ${modelo.rol}');
  }

  Future<void> _limpiarSesion() async {
    await _storage.delete(key: AppConfig.claveToken);
    await _storage.delete(key: AppConfig.claveUsuario);
    await _storage.delete(key: AppConfig.claveRol);
    await _storage.delete(key: AppConfig.claveTelefonoVigilante);
    await _storage.delete(key: AppConfig.claveAreaVigilante);
    AppLogger.info(_modulo, 'Sesión eliminada');
  }
}