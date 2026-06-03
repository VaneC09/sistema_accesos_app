// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_logger.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Centralized logging (MPF-OMEGA-05 §6.6).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/foundation.dart';

enum LogLevel { info, warning, error, critical }

class AppLogger {
  AppLogger._();

  static final RegExp _bearer = RegExp(
    r'Bearer\s+[\w\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _tokenJson = RegExp(
    r'"(?:token|access_token|refresh_token)"\s*:\s*"[^"]*"',
    caseSensitive: false,
  );
  static final RegExp _correo = RegExp(
    r'[\w.\-+]+@[\w.\-]+\.\w{2,}',
  );
  static final RegExp _telefono10 = RegExp(r'\b\d{10}\b');

  /// Debug only: HTTP bodies and large payloads.
  static bool get detalleHabilitado => kDebugMode;

  static void info(String modulo, String descripcion) {
    _registrar(LogLevel.info, modulo, descripcion);
  }

  static void warning(String modulo, String descripcion) {
    _registrar(LogLevel.warning, modulo, descripcion);
  }

  static void error(String modulo, String descripcion) {
    _registrar(LogLevel.error, modulo, descripcion);
  }

  static void critical(String modulo, String descripcion) {
    _registrar(LogLevel.critical, modulo, descripcion);
  }

  /// Debug INFO (not written in release builds).
  static void infoDetalle(String modulo, String descripcion) {
    if (!detalleHabilitado) return;
    info(modulo, descripcion);
  }

  /// Redacts tokens, emails, and phones before logging.
  static String sanitizar(String texto) {
    var s = texto;
    s = s.replaceAll(_bearer, 'Bearer [REDACTED]');
    s = s.replaceAll(_tokenJson, '"token":"[REDACTED]"');
    s = s.replaceAllMapped(_correo, (m) {
      final v = m.group(0)!;
      final partes = v.split('@');
      if (partes.length != 2) return '[EMAIL]';
      final local = partes.first;
      final enmascarado =
          local.length <= 2 ? '**' : '${local.substring(0, 2)}***';
      return '$enmascarado@${partes.last}';
    });
    s = s.replaceAllMapped(_telefono10, (_) => '**********');
    return s;
  }

  static void _registrar(
    LogLevel nivel,
    String modulo,
    String descripcion,
  ) {
    if (!kDebugMode && nivel == LogLevel.info) return;

    final ahora = DateTime.now().toIso8601String();
    final nivelTexto = _nivelTexto(nivel);
    final mensaje =
        '[$ahora] [$nivelTexto] [$modulo] ${sanitizar(descripcion)}';

    if (kDebugMode) {
      debugPrint(mensaje);
    }

    // TODO: En producción integrar con servicio de logs remoto (solo WARNING+)
  }

  static String _nivelTexto(LogLevel nivel) {
    switch (nivel) {
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARNING';
      case LogLevel.error:
        return 'ERROR';
      case LogLevel.critical:
        return 'CRITICAL';
    }
  }
}
