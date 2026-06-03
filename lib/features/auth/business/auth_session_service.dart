// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : auth_session_service.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Security guard session lifecycle.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/app_logger.dart';
import 'session_state.dart';

class AuthSessionService {
  static const String _modulo = 'AUTH_SESSION_SERVICE';
  final FlutterSecureStorage _storage;

  AuthSessionService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // ── Shift start ──────────────────────────────────────────────────────────
  /// Called ONCE on login. Sets shift start time.
  Future<void> iniciarJornada() async {
    final ahora = DateTime.now().millisecondsSinceEpoch.toString();
    await _storage.write(key: AppConfig.claveInicioJornada, value: ahora);
    await _storage.write(key: AppConfig.claveUltimaActividadVigilante, value: ahora);
    AppLogger.info(_modulo, 'Jornada iniciada: $ahora');
  }

  // ── Record activity ───────────────────────────────────────────────────────
  /// Resets INACTIVITY counter (does not affect shift limit).
  Future<void> registrarActividad() async {
    final ahora = DateTime.now().millisecondsSinceEpoch.toString();
    await _storage.write(key: AppConfig.claveUltimaActividadVigilante, value: ahora);
  }

  // ── Verify session ───────────────────────────────────────────────────────
  /// Evaluates inactivity first, then shift duration.
  Future<SessionState> esSesionValida() async {
    try {
      // 1. No data → invalid
      final rawActividad =
          await _storage.read(key: AppConfig.claveUltimaActividadVigilante);
      if (rawActividad == null) return SessionState.invalida;

      // 2. Inactividad
      final ultimaActividad =
      DateTime.fromMillisecondsSinceEpoch(int.parse(rawActividad));
      final minutosInactivo =
          DateTime.now().difference(ultimaActividad).inMinutes;

      if (minutosInactivo >= AppConfig.minutosInactividad) {
        AppLogger.warning(_modulo,
            'Expirada por inactividad: $minutosInactivo min');
        return SessionState.inactividad;
      }

      // 3. Jornada laboral
      final rawJornada =
      await _storage.read(key: AppConfig.claveInicioJornada);
      if (rawJornada == null) {
        // No shift timestamp (migration) → set it and continue
        await _storage.write(
          key: AppConfig.claveInicioJornada,
          value: DateTime.now().millisecondsSinceEpoch.toString(),
        );
        return SessionState.valida;
      }

      final inicioJornada =
      DateTime.fromMillisecondsSinceEpoch(int.parse(rawJornada));
      final horasTranscurridas =
          DateTime.now().difference(inicioJornada).inHours;

      if (horasTranscurridas >= AppConfig.horasJornadaLaboral) {
        AppLogger.warning(_modulo,
            'Expirada por jornada: $horasTranscurridas h');
        return SessionState.jornadaFinalizada;
      }

      return SessionState.valida;
    } catch (e) {
      AppLogger.error(_modulo, 'Error al verificar sesión: $e');
      return SessionState.invalida;
    }
  }

  // ── Clear ────────────────────────────────────────────────────────────────
  Future<void> limpiarSesion() async {
    await _storage.delete(key: AppConfig.claveUltimaActividadVigilante);
    await _storage.delete(key: AppConfig.claveInicioJornada);
    AppLogger.info(_modulo, 'Sesión vigilante limpiada');
  }
}